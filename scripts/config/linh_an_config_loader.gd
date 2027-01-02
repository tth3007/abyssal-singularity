class_name LinhAnConfigLoader
extends RefCounted

const DEFAULT_PATH := "res://data/linh_an/sigils.json"
const SCHEMA_VERSION := 1
const ORDER := ["kim", "moc", "thuy", "hoa", "tho", "nhat", "nguyet", "tinh", "thoi_khong"]
const ROOT_KEYS := ["schema_version", "initial_sigil", "initial_essence", "sigils"]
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
	return validate(parser.data)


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
	for index in rows.size():
		var result := _parse_row(rows[index], index)
		if result == null:
			return _failure("sigils[%d] (%s) has invalid fields, order, names or amounts" % [
				index, ORDER[index]
			])
		config.sigils.append(result)
	var success := Result.new()
	success.config = config
	return success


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
