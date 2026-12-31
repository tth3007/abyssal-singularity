class_name SaveCodec
extends RefCounted

# Independent of ConfigService.VERSION and the application version.
const SCHEMA_VERSION := 6
const RETIRED_TALENT := "khoi_nguyen"
var _version := 1
var _awakening: AwakeningCodec
const FIELDS := [
	"schema_version", "saved_at_unix", "simulation_remainder", "essence", "soul_shards",
	"runes", "soul_upgrades", "resonance_links", "lifetime", "settings",
]
const RUNE_FIELDS := ["unlocked", "level", "ascension", "power", "phase", "mastery"]

# Godot accepts duplicate keys, trailing commas and rounded fractional counts.
var _trailing_comma := RegEx.create_from_string(r",\s*[}\]]")
var _numeric_field := RegEx.create_from_string(r'"(\w+)"\s*:\s*([-+.eE0-9]+)')
var _count_literal := RegEx.create_from_string(r"^(0|[1-9][0-9]*)(\.0+)?$")
var _catalog: ConfigCatalog
var _pricing: RuneUpgradePricing


func _init(catalog: ConfigCatalog, pricing: RuneUpgradePricing) -> void:
	_catalog = catalog
	_pricing = pricing
	if catalog.awakening_enabled:
		_version = SCHEMA_VERSION
		_awakening = AwakeningCodec.new(catalog)


func encode(state: GameState, saved_at_unix: int, remainder: float) -> String:
	var runes := {}
	for id: String in state.ordered_rune_ids():
		runes[id] = state.runes[id].snapshot()
		if _version == 1:
			runes[id].erase("mastery_lifetime")
	var data := {
		"schema_version": _version,
		"saved_at_unix": saved_at_unix,
		"simulation_remainder": remainder,
		"essence": state.economy.essence.serialize(),
		"soul_shards": state.economy.soul_shards.serialize(),
		"runes": runes,
		"soul_upgrades": state.soul_upgrades,
		"resonance_links": state.resonance_links,
		"lifetime": {"rebirth_count": state.rebirth_count},
		"settings": {"buy_mode": state.buy_mode, "reduced_motion": state.reduced_motion},
	}
	if (state.awakening == null) != (_awakening == null):
		return ""
	if state.awakening != null:
		data["awakening"] = state.awakening.snapshot()
		data["talents"] = state.talents
		data["singularity"] = state.singularity_snapshot()
		data["purification"] = state.purification.snapshot()
	return JSON.stringify(data, "", true, true)


func decode(text: String) -> SaveResult:
	var invalid := SaveResult.new(SaveResult.Code.CORRUPT)
	var parser := JSON.new()
	if parser.parse(text) != OK or not parser.data is Dictionary:
		return invalid
	var data: Dictionary = parser.data
	var version: Variant = data.get("schema_version")
	if not (version is float or version is int):
		return invalid
	if version > _version:
		return SaveResult.new(SaveResult.Code.FUTURE_VERSION)
	var legacy := _awakening.legacy_range(text) if _awakening != null and version < 2 else Vector2i()
	var token_status := _check_tokens(text, data, legacy)
	if token_status != SaveResult.Code.LOADED:
		return SaveResult.new(token_status)
	if not _count(version):
		return invalid
	var migrated: bool = version < _version
	if migrated and not _migrate(data, text.substr(legacy.x, legacy.y - legacy.x).strip_edges()):
		return invalid
	var fields := FIELDS if _awakening == null else FIELDS + ["awakening", "talents", "singularity", "purification"]
	if not _shape(data, fields) or not _count(data.saved_at_unix) \
			or not _fraction(data.simulation_remainder, _catalog.game.tick_seconds):
		return invalid
	var normalized: bool = version == 3 and data.talents is Array and RETIRED_TALENT in data.talents
	var candidate := _state(data, normalized)
	if candidate == null:
		return invalid
	var result := SaveResult.new(SaveResult.Code.LOADED)
	result.state = candidate
	result.saved_at_unix = int(data.saved_at_unix)
	result.remainder = data.simulation_remainder
	result.migrated = migrated or normalized
	return result


func _check_tokens(text: String, data: Dictionary, legacy: Vector2i) -> SaveResult.Code:
	for field: RegExMatch in _numeric_field.search_all(text):
		if field.get_start() >= legacy.x and field.get_start() < legacy.y:
			continue
		var key := field.get_string(1)
		var literal := field.get_string(2)
		# A second version key must never mask a future version.
		if key == "schema_version" and literal.to_float() > _version:
			return SaveResult.Code.FUTURE_VERSION
		if key not in ["phase", "simulation_remainder", "matter_remainder", "resonance_links"] and _count_literal.search(literal) == null:
			return SaveResult.Code.CORRUPT
	# Each property contributes one colon. A duplicate disappears in the parsed object.
	if text.count(":") != JSON.stringify(data).count(":"):
		return SaveResult.Code.CORRUPT
	if _trailing_comma.search(text) != null and _trailing_comma.search(
			RegEx.create_from_string(r'"(?:\\.|[^"\\])*"').sub(text, "0", true)) != null:
		return SaveResult.Code.CORRUPT
	return SaveResult.Code.LOADED


func _migrate(data: Dictionary, payload: String) -> bool:
	while data.schema_version < _version:
		match int(data.schema_version):
			0:
				if not _migrate_v0(data):
					return false
			1:
				if not _shape(data, FIELDS):
					return false
				_awakening.migrate(data, payload)
			2:
				if not _migrate_v2(data):
					return false
			3:
				if not _shape(data, FIELDS + ["awakening", "talents"]):
					return false
				data.singularity = {"count": 0, "dark_matter": "0"}
				data.schema_version = 4
			4:
				var row: Variant = data.get("singularity")
				if not _shape(row, ["count", "dark_matter"]) or not _count(row.count) \
						or row.count >= _catalog.breakthrough.convergence_count:
					return false
				# v4 never committed the final stage. No grants during migration.
				row["secret_seals"] = "0"
				row["matter_remainder"] = 0.0
				data.schema_version = 5
			5:
				if not _shape(data, FIELDS + ["awakening", "talents", "singularity"]):
					return false
				data.purification = PurificationState.new().snapshot()
				data.schema_version = 6
			_:
				return false
	return true


# Explicit pre-v1 fixture: no accumulator, only the original Rune roster.
# Never apply these defaults to incomplete current saves.
func _migrate_v0(data: Dictionary) -> bool:
	if data.has("simulation_remainder") or not data.get("runes") is Dictionary \
			or not data.runes.has("blood"):
		return false
	for id: String in _catalog.rune_ids():
		if not data.runes.has(id):
			var rune := RuneState.new(_catalog.rune(id).base_power)
			rune.unlocked = false
			data.runes[id] = rune.snapshot()
			data.runes[id].erase("mastery_lifetime")
	data.simulation_remainder = 0.0
	data.schema_version = 1
	return true


func _migrate_v2(data: Dictionary) -> bool:
	if not _shape(data, FIELDS + ["awakening"]) or not data.runes is Dictionary:
		return false
	for row: Variant in data.runes.values():
		if not _shape(row, RUNE_FIELDS):
			return false
		row["mastery_lifetime"] = row.mastery
	data["talents"] = []
	data.schema_version = 3
	return true


func _state(data: Dictionary, retired_talent_present: bool) -> GameState:
	if not data.runes is Dictionary or data.runes.size() != _catalog.rune_ids().size():
		return null
	var economy := EconomyState.new()
	economy.essence = _number(data.essence)
	economy.soul_shards = _number(data.soul_shards)
	if economy.essence == null or economy.soul_shards == null:
		return null
	var runes: Dictionary[String, RuneState] = {}
	var ids := _catalog.rune_ids()
	ids.sort()
	for id: String in ids:
		var rune := _rune(id, data.runes.get(id))
		if rune == null:
			return null
		runes[id] = rune
	var state := GameState.new(economy, runes)
	if not _metadata(state, data) or not _progression(state, data):
		return null
	if _awakening != null:
		if not _awakening.restore(state, data.awakening) or not _singularity(state, data.singularity):
			return null
		if not _restore_purification(state, data.purification):
			return null
		var allocations: Variant = data.talents
		if retired_talent_present:
			# A valid v3 save could spend one slot on the retired shared prerequisite.
			if allocations.count(RETIRED_TALENT) != 1 or allocations.size() > _catalog.talents.budget(state.awakening.ts):
				return null
			allocations = allocations.duplicate()
			allocations.erase(RETIRED_TALENT)
		if not _catalog.talents.valid_allocations(state.awakening.ts, allocations):
			return null
		state.talents.assign(allocations)
	return state


func _wallet(value: Variant) -> int:
	if not value is String or not value.is_valid_int():
		return -1
	var amount := int(value)
	if str(amount) != value or amount < 0 or amount > BreakthroughHandler.LIMIT:
		return -1
	return amount


func _singularity(state: GameState, row: Variant) -> bool:
	if not _shape(row, ["count", "dark_matter", "secret_seals", "matter_remainder"]) \
			or not _count(row.count) or not _fraction(row.matter_remainder, 1.0):
		return false
	var rules := _catalog.breakthrough
	var count := int(row.count)
	if count > rules.convergence_count:
		return false
	# Only the first nine stages consume a cycle. The tenth retains its TS.
	var resets := mini(count, rules.convergence_count - 1)
	if state.rebirth_count - state.awakening.ts < resets * rules.required_ts:
		return false
	var amount := _wallet(row.dark_matter)
	var seals := _wallet(row.secret_seals)
	if amount < 0 or seals < 0 or (count == 0 and amount != 0):
		return false
	if count == rules.convergence_count:
		if state.awakening.ts < rules.required_ts:
			return false
	elif seals != 0 or row.matter_remainder != 0.0:
		return false
	state.breakthroughs = count
	state.dark_matter = amount
	state.secret_seals = seals
	state.matter_remainder = row.matter_remainder
	return true


func _restore_purification(state: GameState, row: Variant) -> bool:
	var ids := PurificationState.TIERS
	if not _shape(row, ["tiers", "energy"]) or not _shape(row.tiers, ids):
		return false
	if state.breakthroughs == 0 and row != state.purification.snapshot():
		return false
	var energy := _number(row.energy)
	if energy == null:
		return false
	for index: int in ids.size():
		var tier: Variant = row.tiers[ids[index]]
		if not _shape(tier, ["owned", "bought"]):
			return false
		var owned := _number(tier.owned)
		var bought := _wallet(tier.bought)
		if owned == null or bought < 0 or owned.compare(BigNumber.parse(str(bought))) < 0:
			return false
		if index == 0 and owned.compare(BigNumber.parse(str(bought))) != 0:
			return false
		state.purification.owned[index] = owned
		state.purification.bought[index] = bought
	state.purification.energy = energy
	return true


func _rune(id: String, row: Variant) -> RuneState:
	var fields := RUNE_FIELDS if _version == 1 else RUNE_FIELDS + ["mastery_lifetime"]
	if not _shape(row, fields) or not row.unlocked is bool \
			or not _count(row.ascension) or not _count(row.level) \
			or not _fraction(row.phase, 1.0):
		return null
	if row.level < 1 or row.level > _pricing.level_cap(int(row.ascension)):
		return null
	var power := _number(row.power)
	var mastery := _number(row.mastery)
	var lifetime := _number(row.mastery_lifetime) if _version >= 3 else mastery
	var base := _catalog.rune(id).base_power
	if power == null or power.compare(base) < 0 or mastery == null \
			or mastery.compare(mastery.floor_approx()) != 0 or lifetime == null \
			or lifetime.compare(lifetime.floor_approx()) != 0 or lifetime.compare(mastery) < 0:
		return null
	if not row.unlocked and (id == "blood" or row.level != 1 or row.ascension != 0 \
			or row.phase != 0.0 or power.compare(base) != 0):
		return null
	var rune := RuneState.new(power, row.phase, mastery)
	if _version >= 3:
		rune.mastery_lifetime = lifetime
	rune.unlocked = row.unlocked
	rune.level = int(row.level)
	rune.ascension = int(row.ascension)
	return rune


func _metadata(state: GameState, data: Dictionary) -> bool:
	if not _shape(data.lifetime, ["rebirth_count"]) or not _count(data.lifetime.rebirth_count):
		return false
	if not _shape(data.settings, ["buy_mode", "reduced_motion"]) \
			or not data.settings.reduced_motion is bool:
		return false
	var mode: Variant = data.settings.buy_mode
	if not mode is String or (mode != "max" and not RunePurchaseHandler.FIXED_COUNTS.has(mode)):
		return false
	state.rebirth_count = int(data.lifetime.rebirth_count)
	state.buy_mode = mode
	state.reduced_motion = data.settings.reduced_motion
	return true


func _progression(state: GameState, data: Dictionary) -> bool:
	if not data.soul_upgrades is Dictionary or not data.resonance_links is Array \
			or data.resonance_links.size() > _catalog.max_resonance_links:
		return false
	var ids: Array = data.soul_upgrades.keys()
	ids.sort()
	for id: String in ids:
		var upgrade := _catalog.upgrade(id)
		var level: Variant = data.soul_upgrades[id]
		if upgrade == null or not _count(level) or (upgrade.has_max_level and level > upgrade.max_level):
			return false
		state.soul_upgrades[id] = int(level)
	var used := {}
	for id: Variant in data.resonance_links:
		if not id is String or state.rebirth_count == 0:
			return false
		var pair := _catalog.resonance_pair(id)
		if pair == null:
			return false
		for rune_id: String in pair.rune_ids:
			if used.has(rune_id):
				return false
			used[rune_id] = true
		state.resonance_links.append(id)
	return true


func _shape(value: Variant, fields: Array) -> bool:
	return value is Dictionary and value.size() == fields.size() and value.has_all(fields)


func _count(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(value) and value >= 0 \
			and value < BigNumber.EXACT_FLOAT_LIMIT and floorf(value) == value


func _fraction(value: Variant, upper: float) -> bool:
	return (value is float or value is int) and is_finite(value) and value >= 0 and value < upper


func _number(value: Variant) -> BigNumber:
	if not _shape(value, ["m", "e"]):
		return null
	var number := BigNumber.deserialize(value)
	if number == null or number.serialize().e != value.e:
		return null
	# Accept both "1" (documented) and "1.0" (Godot), never a lossy underflow to zero.
	if number.compare(BigNumber.new()) == 0 and value.m != "0":
		return null
	return number
