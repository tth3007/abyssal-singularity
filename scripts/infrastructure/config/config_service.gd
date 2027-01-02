class_name ConfigService
extends RefCounted

const VERSION := 1

var _schema := ConfigSchema.new()
var _errors := PackedStringArray()


func errors() -> PackedStringArray:
	return _errors.duplicate()


func load_catalog(root: String = "res://data", enable_awakening: bool = false) -> ConfigCatalog:
	_errors.clear()
	var documents := {}
	var paths := ConfigSchema.OBJECTS.keys()
	for path: String in ConfigSchema.COLLECTIONS:
		if path not in paths:
			paths.append(path)
	for path: String in paths:
		var document: Variant = _read(root.path_join(path + ".json"))
		if document != null:
			documents[path] = document
	if not _errors.is_empty():
		return null
	return _decode(documents, enable_awakening)


func _read(path: String) -> Variant:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_errors.append("%s: could not read (%s)" % [path, error_string(FileAccess.get_open_error())])
		return null
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		_errors.append("%s:%d: %s" % [path, parser.get_error_line(), parser.get_error_message()])
		return null
	var raw: Variant = parser.data
	if not raw is Dictionary or not _supported_version(raw.get("schema_version")):
		_errors.append("%s: expected config schema_version %d" % [path, VERSION])
		return null
	raw.erase("schema_version")
	return raw


func _supported_version(value: Variant) -> bool:
	return (value is float or value is int) and value == VERSION


func _decode(documents: Dictionary, enable_awakening: bool) -> ConfigCatalog:
	var objects := {}
	var records := {}
	for path: String in documents:
		var kind: String = ConfigSchema.COLLECTIONS.get(path, "")
		var shape: Dictionary = ConfigSchema.OBJECTS.get(path, {kind: "array"})
		var object := _schema.decode(documents[path], shape, path, _errors)
		objects[path] = object
		if not kind.is_empty() and object.has(kind):
			records[kind] = _decode_records(object[kind], kind, path)
	if not _errors.is_empty():
		return null
	if not PhantomSystem.valid_config(objects["progression/phantoms"].cooldown_ticks,
			objects["config/game_config"].tick_seconds, records.phantoms, records.array_nodes):
		_errors.append("phantoms: invalid gates or cooldown")
	if not DarkHallSystem.valid_config(objects["progression/dark_hall"].shop_gate, records.dark_upgrades,
			objects["progression/breakthrough"].convergence_count):
		_errors.append("dark_hall: invalid gates, ranks or prices")
	var purification: Dictionary = objects["generators/purification"]
	if records.tiers.keys() != PurificationState.TIERS or purification.price_growth_tenths not in range(11, 100) \
			or purification.amplification_factor > 1.0:
		_errors.append("purification: invalid tier order, growth or amplification")
	var max_rate := BigNumber.parse("1")
	for tier: Dictionary in records.tiers.values():
		if tier.output_per_second.compare(max_rate) > 0:
			_errors.append("purification.%s.output_per_second: expected at most 1" % tier.id)
	if objects["config/economy"].power_growth.compare(BigNumber.parse("1")) <= 0:
		_errors.append("economy: expected increasing power")
	_check_references(records)
	var reset: Dictionary = objects["progression/breakthrough"]
	var threshold: BigNumber = reset.threshold
	if reset.income_growth != 1.5 or threshold.compare(BigNumber.parse("1e38")) != 0 \
			or reset.threshold_growth.compare(BigNumber.parse("100")) != 0 \
			or reset.matter_base != 2 or reset.matter_per_stage != 1 \
			or reset.convergence_count != 10 or objects["talents/talents"].unlock_ts != records.gates.size():
		_errors.append("breakthrough: expected 1e38 x100 per stage, matter 2 + 1, the Transcendence gate and ten stages")
	var nodes: Dictionary = records.array_nodes
	var stages := {"income": 1, "level_cost": 2, "echo_core": 3, "soul": 4,
		"echo_shop": 5, "echo_talent": 7, "convergence": reset.convergence_count}
	if nodes.keys() != stages.keys() or reset.seal_gift != 10 or reset.passive_factor != 0.1:
		_errors.append("breakthrough: invalid Array, passive or Eclipse gift")
	else:
		for id: String in nodes:
			var factor: float = nodes[id].factor
			var valid := factor == 1.0
			if id in ["income", "soul"]:
				valid = factor > 1.0 and factor < BigNumber.EXACT_FLOAT_LIMIT
			elif id == "level_cost":
				valid = factor < 1.0
			if nodes[id].stage != stages[id] or not valid:
				_errors.append("breakthrough: invalid stage or factor for " + id)
	var ranks: Dictionary = objects["progression/ascension"]
	if ranks.rank_limit < ranks.base_max_rank:
		_errors.append("ascension: rank limit is below the base rank")
	AwakeningSchema.validate(objects, records, _errors)
	TalentSchema.validate(objects["talents/talents"], records.talents, _errors)
	if not _errors.is_empty():
		return null
	return _build_catalog(objects, records, enable_awakening)


func _decode_records(raw: Array, kind: String, path: String) -> Dictionary:
	var records := {}
	for index: int in raw.size():
		var where := "%s.%s[%d]" % [path, kind, index]
		if not raw[index] is Dictionary:
			_errors.append("%s: expected object" % where)
			continue
		var row := _schema.decode(raw[index], ConfigSchema.RECORDS[kind], where, _errors)
		if not row.has("id"):
			continue
		if records.has(row.id):
			_errors.append("%s: duplicate id %s" % [where, row.id])
		records[row.id] = row
	return records


func _check_references(records: Dictionary) -> void:
	if not records.runes.has("blood"):
		_errors.append("runes: missing starting rune blood")
	var seen_effects := {}
	for row: Dictionary in records.upgrades.values():
		if seen_effects.has(row.effect_type):
			_errors.append("upgrades.%s: duplicate upgrade effect %s" % [row.id, row.effect_type])
		seen_effects[row.effect_type] = true
	var seen_pairs := {}
	for row: Dictionary in records.pairs.values():
		var ids: Array = row.rune_ids.duplicate()
		ids.sort()
		var key := ":".join(ids)
		if seen_pairs.has(key):
			_errors.append("pairs.%s: duplicate rune pair" % row.id)
		seen_pairs[key] = true
		for id: String in ids:
			if not records.runes.has(id):
				_errors.append("pairs.%s: unknown rune %s" % [row.id, id])
	var previous := BigNumber.new()
	var previous_bonus := 0.0
	for row: Dictionary in records.milestones.values():
		var threshold: BigNumber = row.threshold
		if threshold.compare(previous) <= 0:
			_errors.append("milestones.%s: thresholds must increase" % row.id)
		previous = threshold
		if row.bonus <= previous_bonus or row.bonus > 1.0:
			_errors.append("milestones.%s: bonuses must increase and be at most 1" % row.id)
		previous_bonus = row.bonus


func _build_catalog(objects: Dictionary, records: Dictionary, enable_awakening: bool) -> ConfigCatalog:
	var runes := {}
	var upgrades := {}
	var pairs := {}
	var milestones := {}
	for id: String in records.runes:
		runes[id] = RuneConfig.new(records.runes[id])
	for id: String in records.upgrades:
		upgrades[id] = UpgradeConfig.new(records.upgrades[id])
	for id: String in records.pairs:
		pairs[id] = ResonancePairConfig.new(records.pairs[id])
	for id: String in records.milestones:
		milestones[id] = MasteryMilestoneConfig.new(records.milestones[id])
	var purification: Dictionary = objects["generators/purification"]
	return ConfigCatalog.new({
		"phantoms": PhantomSystem.new(objects["progression/phantoms"].cooldown_ticks, records.phantoms),
		"dark_hall": DarkHallSystem.new(objects["progression/dark_hall"].shop_gate, records.dark_upgrades),
		"purification": PurificationSystem.new(records.tiers, purification.price_growth_tenths,
			purification.amplification_factor),
		"awakening_enabled": enable_awakening,
		"breakthrough": BreakthroughHandler.new(objects["progression/breakthrough"],
			records.array_nodes, objects["talents/talents"].unlock_ts),
		"talents": TalentSystem.new(objects["talents/talents"], records.talents),
		"awakening": AwakeningConfig.new(records.permissions, records.forms, objects["thuc_tinh/refinement"]),
		"cycle_gates": CycleGates.new(records.gates, objects["progression/cycle_rebirth"],
			objects["progression/breakthrough"].threshold_growth, objects["progression/breakthrough"].convergence_count),
		"game": GameConfig.new(objects["config/game_config"]),
		"offline": OfflineConfig.new(objects["config/offline"]),
		"economy": EconomyConfig.new(objects["config/economy"]),
		"ascension": AscensionConfig.new(objects["progression/ascension"]),
		"rebirth": RebirthConfig.new(objects["progression/rebirth"]),
		"max_resonance_links": objects["resonance/resonance"].max_links,
		"runes": runes, "upgrades": upgrades, "pairs": pairs, "milestones": milestones,
	})
