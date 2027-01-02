class_name LinhAnSave
extends RefCounted

## Only write schema 2. Schema 1 remains readable in either committed slot.
const VERSION := 2
const MAX_UTC_MS := 9007199254740991
const FIELDS := ["schema_version", "profile", "saved_utc_ms", "language", "essence",
	"percent", "keep", "buy_mode", "sigils"]
const ROW_FIELDS := ["unlocked", "level", "ascensions", "phase_ms", "stones"]

var state: LinhAnState
var saved_utc_ms: int
var source_payload: String # Exact validated generation for backup and stale-writer checks.


static func encode(config: LinhAnConfig, profile: String, player: LinhAnState, utc_ms: int) -> String:
	if player == null or not player.is_valid(config) or utc_ms < 0 or utc_ms > MAX_UTC_MS:
		return ""
	return _canonical(profile, player, utc_ms, VERSION)


static func _canonical(profile: String, player: LinhAnState, utc_ms: int, version: int) -> String:
	var rows := {}
	for id in player.sigils:
		var row := player.sigils[id]
		rows[id] = {
			"unlocked": row.level > 0, "level": row.level, "ascensions": row.ascensions,
			"phase_ms": row.phase_ms, "stones": row.stones.serialize()
		}
		if version == VERSION:
			rows[id]["claimed"] = row.claimed
	var data := {
		"schema_version": version, "profile": profile, "saved_utc_ms": utc_ms, "language": "vi",
		"essence": player.essence.serialize(), "percent": player.percent,
		"keep": player.keep, "buy_mode": player.buy_mode, "sigils": rows
	}
	if version == VERSION:
		data["broken_seals"] = player.broken_seals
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
	if version not in [1, VERSION]:
		return null
	var player := LinhAnState.new(config)
	if version == VERSION:
		if not _integer(data.get("broken_seals")):
			return null
		player.broken_seals = int(data.broken_seals)
	player.essence = BigDecimal.parse(data.essence)
	player.percent = int(data.percent)
	player.keep = data.keep
	player.buy_mode = int(data.buy_mode)
	for id in player.sigils:
		if not _read_row(data.sigils.get(id), player.sigils[id], version):
			return null
	if not player.is_valid(config):
		return null
	var stamp := int(data.saved_utc_ms)
	# Reject duplicate/extra keys, non-integer tokens and precision lost by JSON parsing.
	# Compare with the source codec first. Only a valid legacy record may
	# carry the new zero defaults into the session's atomic activation write.
	if _canonical(profile, player, stamp, version) != text:
		return null
	var record := LinhAnSave.new()
	record.source_payload = text
	record.state = player
	record.saved_utc_ms = stamp
	return record


static func _read_row(value: Variant, row: LinhAnState.Sigil, version: int) -> bool:
	if not value is Dictionary or not value.has_all(ROW_FIELDS) \
			or not value.unlocked is bool or not _integer(value.level) \
			or not _integer(value.ascensions) or not _integer(value.phase_ms):
		return false
	if version == VERSION:
		if not _integer(value.get("claimed")):
			return false
		row.claimed = int(value.claimed)
	row.level = int(value.level)
	row.ascensions = int(value.ascensions)
	row.phase_ms = int(value.phase_ms)
	row.stones = BigDecimal.parse(value.stones)
	return value.unlocked == (row.level > 0)


static func _integer(value: Variant) -> bool:
	if not value is float and not value is int:
		return false
	var number := float(value)
	return is_finite(number) and absf(number) <= MAX_UTC_MS and number == floor(number)
