class_name LinhAnSave
extends RefCounted

## Only write schema 3. Schemas 1 and 2 remain readable in either committed slot.
const VERSION := 3
const MAX_UTC_MS := 9007199254740991
const FIELDS := ["schema_version", "profile", "saved_utc_ms", "language", "essence",
	"percent", "keep", "buy_mode", "sigils"]
const ROW_FIELDS := ["unlocked", "level", "ascensions", "stones"]

var state: LinhAnState
var saved_utc_ms: int
var source_payload: String # Exact validated generation for backup and stale-writer checks.


static func encode(config: LinhAnConfig, profile: String, player: LinhAnState, utc_ms: int) -> String:
	if player == null or not player.is_valid(config) or utc_ms < 0 or utc_ms > MAX_UTC_MS:
		return ""
	return _canonical(profile, player, utc_ms, VERSION)


static func _canonical(profile: String, player: LinhAnState, utc_ms: int, version: int,
		legacy_ms: Dictionary = {}) -> String:
	var rows := {}
	for id in player.sigils:
		var row := player.sigils[id]
		rows[id] = {
			"unlocked": row.level > 0, "level": row.level, "ascensions": row.ascensions,
			"stones": row.stones.serialize()
		}
		if version >= 2:
			rows[id]["claimed"] = row.claimed
		if version == VERSION:
			rows[id]["phase_units"] = row.phase_units
		else:
			rows[id]["phase_ms"] = legacy_ms[id]
	var data := {
		"schema_version": version, "profile": profile, "saved_utc_ms": utc_ms, "language": "vi",
		"essence": player.essence.serialize(), "percent": player.percent,
		"keep": player.keep, "buy_mode": player.buy_mode, "sigils": rows
	}
	if version >= 2:
		data["broken_seals"] = player.broken_seals
	if version == VERSION:
		data["focused_id"] = player.focused_id
	return JSON.stringify(data)


static func decode(config: LinhAnConfig, profile: String, text: String) -> LinhAnSave:
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return null
	var data: Dictionary = json.data
	if not data.has_all(FIELDS) or not _integer(data.schema_version) \
			or not data.profile is String or data.profile != profile \
			or not data.language is String or data.language != "vi" \
			or not _integer(data.saved_utc_ms) or data.saved_utc_ms < 0 \
			or not _integer(data.percent) or not _integer(data.buy_mode) or not data.keep is bool \
			or not data.sigils is Dictionary or data.sigils.size() != config.sigils.size():
		return null
	var version := int(data.schema_version)
	if version not in [1, 2, VERSION]:
		return null
	var player := LinhAnState.new(config)
	if version == VERSION:
		if not data.get("focused_id") is String:
			return null
		player.focused_id = data.focused_id
	if version >= 2:
		if not _integer(data.get("broken_seals")):
			return null
		player.broken_seals = int(data.broken_seals)
	player.essence = BigDecimal.parse(data.essence)
	player.percent = int(data.percent)
	player.keep = data.keep
	player.buy_mode = int(data.buy_mode)
	# Keep source phases separate until the source codec has verified every byte.
	var legacy_ms := {}
	for definition in config.sigils:
		var id := definition.id
		var row := player.sigils[id]
		var value: Variant = data.sigils.get(id)
		if not _read_row(value, row, version):
			return null
		if version < VERSION:
			if not _integer(value.get("phase_ms")) or value.phase_ms < 0 \
					or value.phase_ms >= definition.cycle_seconds * 1000 \
					or (row.level == 0 and value.phase_ms != 0):
				return null
			legacy_ms[id] = int(value.phase_ms)
	if not player.is_valid(config):
		return null
	var stamp := int(data.saved_utc_ms)
	# Reject duplicate/extra keys, non-integer tokens and precision lost by JSON parsing.
	if _canonical(profile, player, stamp, version, legacy_ms) != text:
		return null
	# v1 → v2 keeps the constructor's zero seals/claims. Both old versions
	# start v3 focused on Kim. Activation applies offline time only after this.
	for id: String in legacy_ms:
		player.sigils[id].phase_units = legacy_ms[id] * SigilDefinition.UNITS_PER_MS
	var record := LinhAnSave.new()
	record.source_payload = text
	record.state = player
	record.saved_utc_ms = stamp
	return record


static func _read_row(value: Variant, row: LinhAnState.Sigil, version: int) -> bool:
	if not value is Dictionary or not value.has_all(ROW_FIELDS) \
			or not value.unlocked is bool or not _integer(value.level) \
			or not _integer(value.ascensions):
		return false
	if version == VERSION:
		if not _integer(value.get("phase_units")):
			return false
		row.phase_units = int(value.phase_units)
	if version >= 2:
		if not _integer(value.get("claimed")):
			return false
		row.claimed = int(value.claimed)
	row.level = int(value.level)
	row.ascensions = int(value.ascensions)
	row.stones = BigDecimal.parse(value.stones)
	return value.unlocked == (row.level > 0)


static func _integer(value: Variant) -> bool:
	if not value is float and not value is int:
		return false
	var number := float(value)
	return is_finite(number) and absf(number) <= MAX_UTC_MS and number == floor(number)
