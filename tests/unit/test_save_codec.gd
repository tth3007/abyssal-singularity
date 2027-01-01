extends RefCounted

var _catalog: ConfigCatalog
var _codec: SaveCodec
var _failures := PackedStringArray()


func run() -> PackedStringArray:
	_catalog = ConfigService.new().load_catalog()
	_codec = SaveCodec.new(_catalog, GameBootstrap.create_pricing(_catalog))
	_round_trip()
	_version_guard()
	_invalid_values()
	_check_tokens_and_clock()
	return _failures


func _round_trip() -> void:
	var state := GameBootstrap.create_state(_catalog)
	state.economy.essence = BigNumber.parse("9.999999999999998e9223372036854775807")
	state.economy.soul_shards = BigNumber.parse("1.25e-9223372036854775808")
	state.runes.blood.mastery = BigNumber.parse("1e400")
	state.runes.blood.level = 125
	state.runes.blood.ascension = 1
	state.runes.blood.phase = 0.00416666666667
	state.runes.flame.unlocked = true
	state.rebirth_count = 2
	state.soul_upgrades["exponent"] = 20
	state.resonance_links.append("blood_flame")
	state.buy_mode = "max"
	state.reduced_motion = true
	var encoded := _codec.encode(state, 1234, 0.125)
	var restored := _codec.decode(encoded)
	if restored.code != SaveResult.Code.LOADED \
			or restored.state.snapshot() != state.snapshot() or restored.saved_at_unix != 1234 \
			or restored.remainder != 0.125 or restored.state.rebirth_count != 2 \
			or restored.state.soul_upgrades != state.soul_upgrades \
			or restored.state.economy.soul_shards.serialize() != state.economy.soul_shards.serialize() \
			or restored.state.resonance_links != state.resonance_links \
			or restored.state.buy_mode != "max" or not restored.state.reduced_motion \
			or _codec.encode(restored.state, 1234, restored.remainder) != encoded:
		_failures.append("Save round trip changed persisted fields or numeric boundaries.")
	var raw: Dictionary = JSON.parse_string(encoded)
	var ids: Array = raw.runes.keys()
	ids.reverse()
	var reversed := {}
	for id: String in ids:
		reversed[id] = raw.runes[id]
	raw.runes = reversed
	var decoded := _codec.decode(JSON.stringify(raw, "", false, true))
	if decoded.state == null or decoded.state.runes.keys() != state.ordered_rune_ids():
		_failures.append("Loading must restore deterministic Rune order.")


func _version_guard() -> void:
	var current := _codec.encode(GameBootstrap.create_state(_catalog), 42, 0.0)
	var data: Dictionary = JSON.parse_string(current)
	if data.schema_version != SaveCodec.SCHEMA_VERSION or data.economy_rules != "core_v2" or data.runes.blood.has("power"):
		_failures.append("Expected V2 only, with derived Power.")
	for version: int in 7:
		data.schema_version = version
		if _codec.decode(JSON.stringify(data)).code != SaveResult.Code.INCOMPATIBLE:
			_failures.append("Accepted older schema " + str(version))


func _check_tokens_and_clock() -> void:
	var state := GameBootstrap.create_state(_catalog)
	var runtime := GameBootstrap.create_runtime(_catalog, state)
	runtime.advance(0.24999999999999997)
	runtime.advance(2e-17)
	var text := _codec.encode(state, 42, runtime.simulation_remainder())
	var saved := _codec.decode(text)
	if saved.state == null or saved.remainder != 0.24999999999999997 \
			or saved.state.snapshot() != GameBootstrap.create_state(_catalog).snapshot():
		_failures.append("Rounded partial step must stay below the tick boundary without a reward.")
	for malformed: String in [
		'{"schema_version":99,' + text.substr(1),
		text.left(-1) + ",}",
		text.replace('"level":1', '"level":1.0000000000000000001'),
		"", "null", "[]", "{",
	]:
		if _codec.decode(malformed).state != null:
			_failures.append("Accepted ambiguous or malformed JSON.")


func _invalid_values() -> void:
	var text := _codec.encode(GameBootstrap.create_state(_catalog), 42, 0.125)
	var bad := {
		"schema_version": [null, "1", -1, 0, 0.5],
		"saved_at_unix": ["42", -1, 0.5, 9007199254740992],
		"simulation_remainder": [null, false, -0.1, _catalog.game.tick_seconds],
		"essence": [null, 1, {"m": 1, "e": "1"}, {"m": "1", "e": 1},
			{"m": "0", "e": "1"}, {"m": "-1", "e": "0"}, {"m": "NaN", "e": "0"},
			{"m": "1", "e": "9223372036854775808"}, {"m": "1", "e": "-9223372036854775809"}],
		"soul_shards": [{}], "soul_upgrades": [{"unknown": 1}, {"exponent": 21}],
		"resonance_links": [["unknown"], ["blood_flame", "blood_flame"]],
		"lifetime": [{"rebirth_count": -1}], "settings": [{"buy_mode": "?"}],
		"runes.blood.level": [0, 1.5, 101], "runes.blood.ascension": [-1, 9007199254740991],
		"runes.blood.unlocked": [false, 1], "runes.blood.phase": [-1, "0", 1.0],
		"runes.blood.mastery": [{"m": "1", "e": "-1"}], "runes.flame.level": [2],
		"runes.blood.power": [{"m": "0", "e": "0"}],
	}
	for key: String in bad:
		for value: Variant in bad[key]:
			var data: Dictionary = JSON.parse_string(text)
			data.lifetime.rebirth_count = 1
			var parts := key.split(".")
			var target := data
			for i: int in parts.size() - 1:
				target = target[parts[i]]
			target[parts[-1]] = value
			_reject(data, key)
	var missing: Dictionary = JSON.parse_string(text)
	missing.runes.erase("void")
	_reject(missing, "missing Rune")
	missing.runes.unknown = missing.runes.blood
	_reject(missing, "unknown Rune")
	missing.erase("settings")
	_reject(missing, "incomplete envelope")


func _reject(data: Dictionary, label: String) -> void:
	var result := _codec.decode(JSON.stringify(data, "", true, true))
	if result.state != null or result.code not in [SaveResult.Code.CORRUPT, SaveResult.Code.INCOMPATIBLE]:
		_failures.append("Accepted malformed save: " + label)
