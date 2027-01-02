class_name LinhAnConfigLoader
extends RefCounted

const DEFAULT_PATH := "res://data/linh_an/sigils.json"
const SCHEMA_VERSION := 1
const ORDER := ["kim", "moc", "thuy", "hoa", "tho", "nhat", "nguyet", "tinh", "thoi_khong"]
const ROOT_KEYS := ["schema_version", "initial_sigil", "initial_essence", "sigils",
	"seal_percentages", "milestones", "line_levels", "bonus_percent_per_tier", "focus_units_per_ms"]
# Approved schema constraints (§1.10–11, §1.13–14). Never substitute defaults for missing data.
const LINE_LEVELS := [25, 50, 100, 200]
const BONUS_PERCENT := 5
const FOCUS_UNITS := 3
const SEAL_PERCENTAGES := [20, 30, 50]
const MILESTONE_TARGETS := [10, 25, 50, 1, 75, 100]
const REWARDS := ["10", "100", "600", "1000", "3000", "8000"]
const ROW_KEYS := [
	"id", "name_vi", "stone_name_vi", "stone_short_vi", "cycle_seconds", "exchange_rate",
	"unlock_essence", "unlock_stones_each_prior", "base_upgrade_cost"
]


class Result extends RefCounted:
	var config: LinhAnConfig
	var error := ""


## Fail closed. A missing, unreadable or invalid file never yields partial data.
static func load_file(path: String = DEFAULT_PATH) -> Result:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _failure("Cannot open Linh An config: " + path)
	return parse_text(file.get_as_text())


static func parse_text(source: String) -> Result:
	var parser := JSON.new()
	if parser.parse(source) != OK:
		return _failure("Invalid JSON at line %d: %s" % [
			parser.get_error_line(), parser.get_error_message()
		])
	var result := validate(parser.data)
	if result.config != null and not _strict_tokens(source, parser.data):
		return _failure("Duplicate keys or non-canonical JSON tokens")
	return result


## Godot accepts duplicate keys, trailing commas and numeric tokens that round
## to integers. Compare structure and integer tokens after masking JSON strings
## (including escaped quotes). Keep key order and allow JSON's 10.0 spelling.
static func _strict_tokens(source: String, parsed: Dictionary) -> bool:
	var strings := RegEx.create_from_string(r'"(?:[^"\\\x00-\x1f]|\\.)*"')
	var whitespace := RegEx.create_from_string(r'[ \t\r\n]+')
	var decimals := RegEx.create_from_string(r'\.0+(?=[,}\]])')
	var tokens := whitespace.sub(strings.sub(source, "_", true), "", true)
	var canonical := strings.sub(JSON.stringify(parsed, "", false), "_", true)
	return decimals.sub(tokens, "", true) == decimals.sub(canonical, "", true)


static func validate(value: Variant) -> Result:
	if not value is Dictionary:
		return _failure("Config root must be an object")
	var root: Dictionary = value
	if not _exact_keys(root, ROOT_KEYS):
		return _failure("Config root fields do not match schema")
	if not _whole_number(root["schema_version"], SCHEMA_VERSION, SCHEMA_VERSION):
		return _failure("Unsupported schema_version")
	if not root["initial_sigil"] is String or root["initial_sigil"] != ORDER[0]:
		return _failure("initial_sigil must be kim")
	var initial := _whole_amount(root["initial_essence"], false)
	if initial == null:
		return _failure("initial_essence must be a canonical nonnegative integer string")
	if not root["sigils"] is Array:
		return _failure("sigils must be an ordered array")
	var rows: Array = root["sigils"]
	if rows.size() != ORDER.size():
		return _failure("Expected exactly nine sigils")

	var config := LinhAnConfig.new()
	config.schema_version = SCHEMA_VERSION
	config.initial_sigil = String(root["initial_sigil"])
	config.initial_essence = initial
	if not root.line_levels is Array or root.line_levels.size() != LINE_LEVELS.size() \
			or not _whole_number(root.bonus_percent_per_tier, BONUS_PERCENT, BONUS_PERCENT) \
			or not _whole_number(root.focus_units_per_ms, FOCUS_UNITS, FOCUS_UNITS):
		return _failure("Invalid Cuu Cung or Tu Linh parameters")
	for i in LINE_LEVELS.size():
		if not _whole_number(root.line_levels[i], LINE_LEVELS[i], LINE_LEVELS[i]):
			return _failure("Invalid Cuu Cung threshold at index %d" % i)
		config.line_levels.append(int(root.line_levels[i]))
	config.bonus_percent_per_tier = int(root.bonus_percent_per_tier)
	config.focus_units_per_ms = int(root.focus_units_per_ms)
	var ratios := _seal_ratios(root.seal_percentages)
	if ratios.is_empty() or not _load_milestones(root.milestones, config):
		return _failure("Invalid seal percentages or Linh Lenh milestones")
	for index in rows.size():
		var result := _parse_row(rows[index], index)
		if result == null:
			return _failure("sigils[%d] (%s) has invalid fields, order, names or amounts" % [
				index, ORDER[index]
			])
		for ratio in ratios:
			var price := result.unlock_essence.multiply(ratio)
			if price.serialize().contains("."):
				return _failure("Non-integral seal price: " + result.id)
			result.seal_costs.append(price)
		config.sigils.append(result)
	var success := Result.new()
	success.config = config
	return success


static func _seal_ratios(value: Variant) -> Array[BigDecimal]:
	var ratios: Array[BigDecimal] = []
	if not value is Array or value.size() != SEAL_PERCENTAGES.size():
		return []
	for i in SEAL_PERCENTAGES.size():
		var expected: int = SEAL_PERCENTAGES[i]
		if not _whole_number(value[i], expected, expected):
			return []
		ratios.append(BigDecimal.parse(str(int(value[i]))).multiply(BigDecimal.parse("0.01")))
	return ratios


static func _load_milestones(value: Variant, config: LinhAnConfig) -> bool:
	if not value is Array or value.size() != MILESTONE_TARGETS.size():
		return false
	for i in MILESTONE_TARGETS.size():
		var entry: Variant = value[i]
		var field := "ascensions" if i == 3 else "level"
		var expected: int = MILESTONE_TARGETS[i]
		if not entry is Dictionary or not _exact_keys(entry, [field, "reward"]) \
				or not _whole_number(entry[field], expected, expected) \
				or not entry.reward is String or entry.reward != REWARDS[i]:
			return false
		var milestone := LinhAnConfig.Milestone.new()
		milestone.requires_ascension = field == "ascensions"
		milestone.target = int(entry[field])
		milestone.reward = BigDecimal.parse(entry.reward)
		config.milestones.append(milestone)
	return true


static func _parse_row(value: Variant, index: int) -> SigilDefinition:
	if not value is Dictionary:
		return null
	var row: Dictionary = value
	if not _exact_keys(row, ROW_KEYS):
		return null
	if not row["id"] is String or row["id"] != ORDER[index]:
		return null
	for key: String in ["name_vi", "stone_name_vi", "stone_short_vi"]:
		if not row[key] is String or String(row[key]).strip_edges().is_empty() \
				or String(row[key]) != String(row[key]).strip_edges():
			return null
	# JSON may decode even integer tokens as floats. Bound before conversion.
	if not _whole_number(row["cycle_seconds"], 1, 86400):
		return null
	var rate := _whole_amount(row["exchange_rate"], true)
	var essence := _whole_amount(row["unlock_essence"], index > 0)
	var stones := _whole_amount(row["unlock_stones_each_prior"], index > 0)
	var cost := _whole_amount(row["base_upgrade_cost"], true)
	if rate == null or essence == null or stones == null or cost == null:
		return null
	if index == 0 and (essence.serialize() != "0" or stones.serialize() != "0"):
		return null

	var sigil := SigilDefinition.new()
	sigil.id = String(row["id"])
	sigil.name_vi = String(row["name_vi"])
	sigil.stone_name_vi = String(row["stone_name_vi"])
	sigil.stone_short_vi = String(row["stone_short_vi"])
	sigil.cycle_seconds = int(row["cycle_seconds"])
	sigil.exchange_rate = rate
	sigil.unlock_essence = essence
	sigil.unlock_stones_each_prior = stones
	sigil.base_upgrade_cost = cost
	return sigil


static func _exact_keys(object: Dictionary, expected: Array) -> bool:
	if object.size() != expected.size():
		return false
	for key: String in expected:
		if not object.has(key):
			return false
	return true


static func _whole_number(value: Variant, lower: int, upper: int) -> bool:
	if not value is int and not value is float:
		return false
	var number := float(value)
	return is_finite(number) and number >= lower and number <= upper and number == floor(number)


## Numeric authority uses R1 BigDecimal, never JSON float. R2 inputs are integers.
static func _whole_amount(value: Variant, positive: bool) -> BigDecimal:
	if not value is String or String(value).contains("."):
		return null
	var parsed := BigDecimal.parse(value)
	if parsed == null or (positive and parsed.serialize() == "0"):
		return null
	return parsed


static func _failure(message: String) -> Result:
	var result := Result.new()
	result.error = message
	return result
