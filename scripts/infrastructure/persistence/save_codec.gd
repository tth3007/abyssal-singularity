class_name SaveCodec
extends RefCounted

# Independent of ConfigService.VERSION and the application version.
const SCHEMA_VERSION := 9
const DARK_HALL_SCHEMA := 8
const LEGACY_CORE_V2_SCHEMA := 7
const RULES := "core_v2"
var _awakening: AwakeningCodec
const FIELDS := [
	"schema_version", "economy_rules", "saved_at_unix", "simulation_remainder", "essence", "soul_shards",
	"runes", "soul_upgrades", "resonance_links", "lifetime", "settings",
]
const RUNE_FIELDS := ["unlocked", "level", "ascension", "phase", "mastery", "mastery_lifetime"]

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
		_awakening = AwakeningCodec.new(catalog)


func encode(state: GameState, saved_at_unix: int, remainder: float) -> String:
	var runes := {}
	for id: String in state.ordered_rune_ids():
		runes[id] = state.runes[id].snapshot()
		runes[id].erase("power")
	var data := {
		"schema_version": SCHEMA_VERSION, "economy_rules": RULES,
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
		data["dark_hall"] = state.dark_hall_levels.duplicate()
		data["phantoms"] = state.phantoms.snapshot()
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
	if version > SCHEMA_VERSION:
		return SaveResult.new(SaveResult.Code.FUTURE_VERSION)
	if (version != LEGACY_CORE_V2_SCHEMA and version != DARK_HALL_SCHEMA and version != SCHEMA_VERSION) or data.get("economy_rules") != RULES:
		return SaveResult.new(SaveResult.Code.INCOMPATIBLE)
	var token_status := _check_tokens(text, data)
	if token_status != SaveResult.Code.LOADED:
		return SaveResult.new(token_status)
	var fields := FIELDS if _awakening == null else FIELDS + ["awakening", "talents", "singularity", "purification"]
	if _awakening != null and version >= DARK_HALL_SCHEMA:
		fields = fields + ["dark_hall"]
	if _awakening != null and version == SCHEMA_VERSION:
		fields = fields + ["phantoms"]
	if not _shape(data, fields) or not _count(data.saved_at_unix) \
			or not _fraction(data.simulation_remainder, _catalog.game.tick_seconds):
		return invalid
	var candidate := _state(data)
	if candidate == null:
		return invalid
	var result := SaveResult.new(SaveResult.Code.LOADED)
	result.state = candidate
	result.saved_at_unix = int(data.saved_at_unix)
	result.remainder = data.simulation_remainder
	return result


func _check_tokens(text: String, data: Dictionary) -> SaveResult.Code:
	for field: RegExMatch in _numeric_field.search_all(text):
		var key := field.get_string(1)
		var literal := field.get_string(2)
		# A second version key must never mask a future version.
		if key == "schema_version" and literal.to_float() > SCHEMA_VERSION:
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


func _state(data: Dictionary) -> GameState:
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
		var hall: Variant = data.get("dark_hall", {})
		if not _catalog.dark_hall.valid_levels(hall, state.breakthroughs):
			return null
		for id: String in hall:
			state.dark_hall_levels[id] = int(hall[id])
		if data.has("phantoms"):
			state.phantoms = _catalog.phantoms.restore(data.phantoms, state.breakthroughs)
			if state.phantoms == null:
				return null
		var allocations: Variant = data.talents
		if not _catalog.talents.valid_allocations(state.awakening.ts, state.breakthroughs, allocations):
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
	if not _shape(row, RUNE_FIELDS) or not row.unlocked is bool \
			or not _count(row.ascension) or not _count(row.level) \
			or not _fraction(row.phase, 1.0):
		return null
	if row.level < 1 or row.level > _pricing.level_cap(int(row.ascension)):
		return null
	var mastery := _number(row.mastery)
	var lifetime := _number(row.mastery_lifetime)
	var base := _catalog.rune(id).base_power
	if mastery == null \
			or mastery.compare(mastery.floor_approx()) != 0 or lifetime == null \
			or lifetime.compare(lifetime.floor_approx()) != 0 or lifetime.compare(mastery) < 0:
		return null
	if not row.unlocked and (id == "blood" or row.level != 1 or row.ascension != 0 \
			or row.phase != 0.0):
		return null
	# Older saves cleared Mastery on each Breakthrough. Lifetime kept every cycle.
	var rune := RuneState.new(base, row.phase, lifetime)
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
