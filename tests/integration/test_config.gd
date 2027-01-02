extends RefCounted

var _failures := PackedStringArray()


func run() -> PackedStringArray:
	var service := ConfigService.new()
	var catalog := service.load_catalog()
	if catalog == null:
		return service.errors()
	_check_catalog(catalog)
	_check_visuals(catalog)
	_check_invalid_catalogs(service)
	return _failures


func _check_catalog(catalog: ConfigCatalog) -> void:
	_expect(catalog.game.tick_seconds == 0.25, "Read typed simulation config")
	_expect(catalog.offline.cap_seconds == 28800 and not catalog.offline.automation, "Read typed offline config")
	var blood := catalog.rune("blood")
	_expect(blood != null and blood == catalog.rune("blood"), "Reuse cached typed Rune")
	_expect(catalog.rune("void").unlock_cost.compare(BigNumber.parse("1e10")) == 0, "Parse large Rune cost")
	_expect(catalog.rune("unknown") == null, "Unknown ID lookup")
	_expect(catalog.upgrade("exponent").max_level == 20, "Read capped upgrade")
	_expect(not catalog.upgrade("multiplier").has_max_level, "Read nullable cap")
	_expect(catalog.resonance_pair("blood_flame").rune_ids == PackedStringArray(["blood", "flame"]), "Resolve pair")
	_expect(catalog.mastery_milestone("cycles_1m").threshold.compare(BigNumber.parse("50000")) == 0, "Read mastery")


func _check_visuals(catalog: ConfigCatalog) -> void:
	var repository := RuneVisualRepository.new()
	for id: String in ["blood", "flame", "light", "nature", "frost", "storm", "shadow", "soul", "time", "void"]:
		var mapped := repository.lookup(id, catalog.rune(id).visual_id)
		_expect(mapped != null, "Map visual for " + id)
		if mapped == null:
			continue
		_expect(mapped.icon != null, "Load icon for " + id)
		if mapped.icon != null:
			var path := "res://assets/runes/icons/v11/%s.png" % id
			_expect(mapped.icon.resource_path == path, "Map approved concept portrait for " + id)
			var dimensions := mapped.icon.get_size()
			_expect(dimensions.x == dimensions.y and dimensions.x >= 128 and dimensions.x <= 256,
				"Concept portrait must be square and 128–256px for " + id)
	var visual := repository.lookup("blood", "blood_visual")
	if visual != null:
		visual.rune_id = "flame"
		_expect(repository.lookup("blood", "blood_visual") != null, "Isolate cached visual")
	_expect(repository.lookup("flame", "blood_visual") == null, "Reject wrong Rune visual")
	_expect(repository.lookup("blood", "../themes/dark_fantasy") == null, "Reject unsafe visual ID")
	_expect(repository.lookup("blood", "missing_visual") == null, "Reject missing resource")


func _check_invalid_catalogs(service: ConfigService) -> void:
	var root := "user://config-test-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	var paths := ConfigSchema.OBJECTS.keys()
	for key: String in ConfigSchema.COLLECTIONS:
		if key not in paths:
			paths.append(key)
	for key: String in paths:
		var fixture := root.path_join(key + ".json")
		DirAccess.make_dir_recursive_absolute(fixture.get_base_dir())
		_write(fixture, FileAccess.get_file_as_string("res://data/" + key + ".json"))
	var rune_path := root.path_join("runes/runes.json")
	var source := FileAccess.get_file_as_string(rune_path)
	_reject(service, root, rune_path, "{", "JSON")
	_reject(service, root, rune_path, source.replace("\"schema_version\": 1", "\"schema_version\": 2"), "schema_version")
	_reject(service, root, rune_path, source.replace("\"flame\"", "\"blood\""), "duplicate id")
	_reject(service, root, rune_path, source.replace("\"flame\"", "\"ember\""), "unknown rune")
	_reject(service, root, rune_path, source.replace("\"base_period\"", "\"base_cycle_seconds\""), "unknown field")
	_reject(service, root, rune_path, source.replace("\"base_period\": 10,", "\"base_period\": 0,"), "base_period")
	_write(rune_path, source)
	_reject_awakening(service, root, "thuc_tinh/formations", "slots", "invalid template")
	_reject_awakening(service, root, "thuc_tinh/refinement", "prices", "invalid price")
	_reject_awakening(service, root, "progression/cycle_rebirth", "gates", "gate count")
	var path := root.path_join("progression/breakthrough.json")
	var reset := FileAccess.get_file_as_string(path)
	_reject(service, root, path, reset.replace("1e38", "1e39"), "breakthrough")
	_reject(service, root, path, reset.replace("\"100\"", "\"10\""), "breakthrough")
	_reject(service, root, path, reset.replace(": 10", ": 11"), "breakthrough")
	_reject(service, root, path, reset.replace("0.90", "1.01"), "breakthrough")
	_reject(service, root, path, reset.replace("echo_shop", "echo_core"), "duplicate id")
	_write(path, reset)
	var gates_path := root.path_join("progression/cycle_rebirth.json")
	var gates := FileAccess.get_file_as_string(gates_path)
	_reject(service, root, gates_path, gates.replace("\"reward\": 14", "\"reward\": 9"), "invalid gate")
	_reject(service, root, gates_path, gates.replace("\"second_factor\": 1.5", "\"second_factor\": 2"), "reward bands")
	_write(gates_path, gates)
	var ascension_path := root.path_join("progression/ascension.json")
	var ascension := FileAccess.get_file_as_string(ascension_path)
	_reject(service, root, ascension_path, ascension.replace("\"rank_limit\": 7", "\"rank_limit\": 3"), "rank limit")
	_write(ascension_path, ascension)
	var purification_path := root.path_join("generators/purification.json")
	var purification := FileAccess.get_file_as_string(purification_path)
	_reject(service, root, purification_path, purification.replace("star_orb", "unknown"), "invalid tier")
	_reject(service, root, purification_path, purification.replace(": 16", ": 10"), "invalid tier")
	var generators: Dictionary = JSON.parse_string(purification)
	for index: int in generators.tiers.size():
		var tier: Dictionary = generators.tiers[index]
		var field := "tiers[%d].output_per_second" % index
		tier.erase("output_per_second")
		_reject(service, root, purification_path, JSON.stringify(generators), field)
		tier.output_per_second = "0"
		_reject(service, root, purification_path, JSON.stringify(generators), field)
		tier.output_per_second = "1.01"
		_reject(service, root, purification_path, JSON.stringify(generators), tier.id + ".output_per_second")
		tier.output_per_second = "1"
	_write(purification_path, JSON.stringify(generators))
	_expect(service.load_catalog(root) != null, "Allow an output rate of one on every tier")
	_write(purification_path, purification)
	var hall_path := root.path_join("progression/dark_hall.json")
	var hall := FileAccess.get_file_as_string(hall_path)
	_reject(service, root, hall_path, hall.replace("[2, 5, 12]", "[2, 2, 12]"), "dark_hall")
	_reject(service, root, hall_path, hall.replace("\"gate\": 10", "\"gate\": 9"), "dark_hall")
	_write(hall_path, hall)
	var phantom_path := root.path_join("progression/phantoms.json")
	var phantom := FileAccess.get_file_as_string(phantom_path)
	_reject(service, root, phantom_path, phantom.replace("\"cooldown_ticks\": 4", "\"cooldown_ticks\": 3"), "phantoms")
	_reject(service, root, phantom_path, phantom.replace("\"gate\": 7", "\"gate\": 6"), "phantoms")
	_write(phantom_path, phantom)
	_expect(service.load_catalog(root) != null and service.errors().is_empty(), "Recover after invalid config")
	for key: String in paths:
		var fixture := root.path_join(key + ".json")
		DirAccess.remove_absolute(fixture)
		DirAccess.remove_absolute(fixture.get_base_dir())
	DirAccess.remove_absolute(root)


func _reject_awakening(service: ConfigService, root: String, key: String, field: String, reason: String) -> void:
	var path := root.path_join(key + ".json")
	var source := FileAccess.get_file_as_string(path)
	var raw: Dictionary = JSON.parse_string(source)
	match field:
		"slots":
			var slots: Array = raw.forms[1].slots
			slots.reverse()
		"prices":
			raw.prices[2] = 0
		"gates":
			raw.gates.pop_back()
	_reject(service, root, path, JSON.stringify(raw), reason)
	_write(path, source)


func _reject(service: ConfigService, root: String, path: String, source: String, reason: String) -> void:
	_write(path, source)
	var catalog := service.load_catalog(root)
	var diagnostic := "\n".join(service.errors())
	_expect(catalog == null and reason.to_lower() in diagnostic.to_lower(), "Reject config: " + reason + " (" + diagnostic + ")")


func _write(path: String, content: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_failures.append("Could not write fixture " + path)
		return
	file.store_string(content)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
