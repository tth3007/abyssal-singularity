class_name LinhAnConfigTests
extends RefCounted


static func run(check: Callable) -> bool:
	var loaded := LinhAnConfigLoader.load_file()
	check.call(loaded.config != null and loaded.error.is_empty(), "load actual Linh An config")
	if loaded.config == null:
		return false
	var config := loaded.config
	check.call(config.schema_version == 1 and config.initial_sigil == "kim", "initial schema and ID")
	check.call(config.initial_essence.serialize() == "10", "initial essence")
	check.call(config.line_levels == [25, 50, 100, 200] and config.bonus_percent_per_tier == 5
		and config.focus_units_per_ms == 3, "approved line and focus parameters")
	check.call(config.sigils.size() == 9, "exact count")
	check.call(config.find_sigil("unknown") == null, "lookup unknown ID")
	# Independent expected values from CORE_V3_CONTRACT §1.2, in canonical order.
	var expected := [
		["kim", "Kim Ấn", "Kim Hoàng Thạch", "Hoàng Thạch", 10, "1", "0", "0", "5"],
		["moc", "Mộc Ấn", "Mộc Lục Thạch", "Lục Thạch", 20, "5", "40", "10", "8"],
		["thuy", "Thủy Ấn", "Thủy Lam Thạch", "Lam Thạch", 30, "25", "300", "30", "15"],
		["hoa", "Hỏa Ấn", "Hỏa Viêm Thạch", "Viêm Thạch", 40, "100", "1800", "60", "90"],
		["tho", "Thổ Ấn", "Thổ Hồng Thạch", "Hồng Thạch", 50, "500", "10800", "100", "540"],
		["nhat", "Nhật Ấn", "Nhật Dương Thạch", "Dương Thạch", 60, "2500", "64800", "200", "3240"],
		["nguyet", "Nguyệt Ấn", "Nguyệt Âm Thạch", "Âm Thạch", 70, "10000", "388800", "300", "19440"],
		["tinh", "Tinh Ấn", "Tinh Xích Thạch", "Xích Thạch", 80, "50000", "2332800", "450", "116640"],
		["thoi_khong", "Thời Không Ấn", "Thời Không Hỗn Độn Thạch", "Hỗn Độn Thạch",
			90, "250000", "13996800", "700", "699840"]
	]
	if config.sigils.size() != expected.size():
		return false
	for i in expected.size():
		var sigil: SigilDefinition = config.sigils[i]
		var actual := [
			sigil.id, sigil.name_vi, sigil.stone_name_vi, sigil.stone_short_vi,
			sigil.cycle_seconds, sigil.exchange_rate.serialize(), sigil.unlock_essence.serialize(),
			sigil.unlock_stones_each_prior.serialize(), sigil.base_upgrade_cost.serialize()
		]
		for j in actual.size():
			check.call(actual[j] == expected[i][j], "contract row %d, field %d" % [i, j])
		check.call(config.find_sigil(sigil.id) == sigil, "lookup ordered ID " + sigil.id)
		check.call(ResourceLoader.exists("res://assets/v3/linh_an/sigils/%s.png" % sigil.id),
			"sigil visual " + sigil.id)
		check.call(ResourceLoader.exists("res://assets/v3/linh_an/stones/%s.png" % sigil.id),
			"stone visual " + sigil.id)
	return _invalid_cases(check)


static func _invalid_cases(check: Callable) -> bool:
	var text := FileAccess.get_file_as_string(LinhAnConfigLoader.DEFAULT_PATH)
	var original: Dictionary = JSON.parse_string(text)
	_expect_error(check, LinhAnConfigLoader.parse_text("{oops"), "invalid JSON")
	_expect_error(check, LinhAnConfigLoader.load_file("res://data/no_such_config.json"), "missing file")
	for value: Variant in [null, [], 1, "text"]:
		_expect_error(check, LinhAnConfigLoader.validate(value), "wrong root type")
	for key: String in ["schema_version", "initial_sigil", "initial_essence", "sigils", "milestones",
			"seal_percentages", "line_levels", "bonus_percent_per_tier", "focus_units_per_ms"]:
		var missing := original.duplicate(true)
		missing.erase(key)
		_expect_error(check, LinhAnConfigLoader.validate(missing), "missing " + key)
	for change: Array in [
		["schema_version", 2], ["schema_version", "1"], ["schema_version", 1.5],
		["initial_sigil", "moc"], ["initial_essence", 10], ["initial_essence", "-1"],
		["initial_essence", "0.5"], ["sigils", {}], ["unexpected", true]
	]:
		var modified := original.duplicate(true)
		modified[change[0]] = change[1]
		_expect_error(check, LinhAnConfigLoader.validate(modified), "bad root " + String(change[0]))
	for invalid: Variant in [null, {}, "25", [25, 50, 100], [25, 50, 100, 200, 300],
			[25, 50, 50, 200], [25, 100, 50, 200], [24, 50, 100, 200], [25, 50, 100, 201],
			[true, 50, 100, 200], [25, "50", 100, 200], [25, 50, 100.1, 200]]:
		var changed := original.duplicate(true)
		changed.line_levels = invalid
		_expect_error(check, LinhAnConfigLoader.validate(changed), "line thresholds")
	for field: String in ["bonus_percent_per_tier", "focus_units_per_ms"]:
		for invalid: Variant in [null, true, "3", "5", -1, 0, 2, 4, 5.5, 1e30]:
			var changed := original.duplicate(true)
			changed[field] = invalid
			_expect_error(check, LinhAnConfigLoader.validate(changed), field)
		var duplicate := text.replace('"' + field + '":', '"' + field + '": 0, "' + field + '":')
		_expect_error(check, LinhAnConfigLoader.parse_text(duplicate), "duplicate " + field)
	var shortened := original.duplicate(true)
	shortened["sigils"].pop_back()
	_expect_error(check, LinhAnConfigLoader.validate(shortened), "eight sigils")
	var extra := original.duplicate(true)
	extra["sigils"].append(extra["sigils"][0])
	_expect_error(check, LinhAnConfigLoader.validate(extra), "ten sigils")
	var swapped := original.duplicate(true)
	var first: Variant = swapped["sigils"][0]
	swapped["sigils"][0] = swapped["sigils"][1]
	swapped["sigils"][1] = first
	_expect_error(check, LinhAnConfigLoader.validate(swapped), "out of order")
	var wrong_type := original.duplicate(true)
	wrong_type["sigils"][0] = null
	_expect_error(check, LinhAnConfigLoader.validate(wrong_type), "null row")
	for change: Array in [
		["id", "kim"], ["id", "../../rogue"], ["id", 2], ["name_vi", ""],
		["name_vi", " "], ["stone_name_vi", null], ["stone_short_vi", " padded "],
		["cycle_seconds", 0], ["cycle_seconds", -1], ["cycle_seconds", 20.5],
		["cycle_seconds", "20"], ["cycle_seconds", 1e20], ["cycle_seconds", true],
		["exchange_rate", "0"], ["exchange_rate", 5], ["exchange_rate", "05"],
		["exchange_rate", "0.5"], ["unlock_essence", "0"], ["unlock_essence", "-1"],
		["unlock_stones_each_prior", "0"], ["unlock_stones_each_prior", "0.5"],
		["base_upgrade_cost", "0"], ["base_upgrade_cost", "1e3"], ["base_upgrade_cost", null],
		["unexpected", true]
	]:
		var changed := original.duplicate(true)
		changed["sigils"][1][change[0]] = change[1]
		_expect_error(check, LinhAnConfigLoader.validate(changed), "bad row " + String(change[0]))
	var wrong_initial := original.duplicate(true)
	wrong_initial["sigils"][0]["unlock_essence"] = "1"
	_expect_error(check, LinhAnConfigLoader.validate(wrong_initial), "first sigil not free")
	var missing_field := original.duplicate(true)
	missing_field["sigils"][2].erase("exchange_rate")
	_expect_error(check, LinhAnConfigLoader.validate(missing_field), "missing rate")
	for invalid: Variant in [null, "20", [20, 30], [20, 30, 50, 0], [20, 50, 30],
			[10, 40, 50], [20.1, 29.9, 50], [true, 30, 50], ["20", 30, 50]]:
		var changed := original.duplicate(true)
		changed.seal_percentages = invalid
		_expect_error(check, LinhAnConfigLoader.validate(changed), "seal percentages")
	for price: String in ["41", "45", "9007199254740993123451"]:
		var changed := original.duplicate(true)
		changed.sigils[1].unlock_essence = price
		_expect_error(check, LinhAnConfigLoader.validate(changed), "non-integral seal cost")
	for invalid: Variant in [null, {}, [], original.milestones.slice(0, 5),
			original.milestones + [original.milestones[5]]]:
		var changed := original.duplicate(true)
		changed.milestones = invalid
		_expect_error(check, LinhAnConfigLoader.validate(changed), "milestone count/type")
	for i in 6:
		var field := "ascensions" if i == 3 else "level"
		for key: String in [field, "reward"]:
			var changed := original.duplicate(true)
			changed.milestones[i].erase(key)
			_expect_error(check, LinhAnConfigLoader.validate(changed), "missing " + key)
		for invalid: Variant in [true, null, 0, -1, "10", 1.5, 99]:
			var changed := original.duplicate(true)
			changed.milestones[i][field] = invalid
			_expect_error(check, LinhAnConfigLoader.validate(changed), "invalid milestone target")
		for invalid: Variant in [true, null, "0", "1", 10, "01", "10.5"]:
			var changed := original.duplicate(true)
			changed.milestones[i].reward = invalid
			_expect_error(check, LinhAnConfigLoader.validate(changed), "invalid reward")
		for invalid: Variant in [null, [], original.milestones[(i + 1) % 6],
				{"level": 10, "ascensions": 1, "reward": "10"}]:
			var changed := original.duplicate(true)
			changed.milestones[i] = invalid
			_expect_error(check, LinhAnConfigLoader.validate(changed), "wrong milestone shape/order")
	for invalid: String in ['"level": 0, "level": 10', '"level": 10.00000000000000001',
			'"level": 10,', '"level": 10, "reward": "0"']:
		var malformed := text.replace('"level": 10,', invalid + ',')
		_expect_error(check, LinhAnConfigLoader.parse_text(malformed), "malformed JSON")
	_expect_error(check, LinhAnConfigLoader.parse_text(text.replace("50]", "50,]")), "trailing comma")
	# Valid huge decimal strings remain exact; schema does not silently round or retune.
	var huge := original.duplicate(true)
	huge["sigils"][8]["base_upgrade_cost"] = "9007199254740993123456"
	var exact := LinhAnConfigLoader.validate(huge)
	check.call(exact.config != null and exact.config.sigils[8].base_upgrade_cost.serialize() ==
		"9007199254740993123456", "exact huge canonical string")
	return true


static func _expect_error(check: Callable, result: LinhAnConfigLoader.Result, label: String) -> void:
	check.call(result.config == null and not result.error.is_empty(), label + " fails closed")
