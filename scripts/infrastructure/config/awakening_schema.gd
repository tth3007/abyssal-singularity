class_name AwakeningSchema
extends RefCounted

# Slot indices refer to stable Rune IDs, independent of JSON ordering or UI coordinates.
const RUNES := ["blood", "flame", "light", "nature", "frost", "storm", "shadow", "soul", "time", "void"]
const TEMPLATES := {
	"tu_linh": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
	"luan_chuyen": [0, 2, 4, 6, 8, 1, 3, 5, 7, 9],
	"ngung_hon": [0, 2, 4, 1, 6, 3, 5, 8, 9, 7],
}
const EFFECTS := {"tu_linh": "income", "luan_chuyen": "speed", "ngung_hon": "exponent"}
const DEFAULTS := ["blood_flame", "light_nature"]


static func validate(objects: Dictionary, records: Dictionary, errors: PackedStringArray) -> void:
	if records.runes.keys() != RUNES \
			or objects["resonance/resonance"].max_links != 2:
		errors.append("awakening: expected ten canonical Runes and two links")
	_pairs(records, errors)
	_forms(records.forms, errors)
	var ranks: Dictionary = objects["thuc_tinh/refinement"]
	if ranks.prices.size() != 5 or ranks.ts > 10 or not is_finite(1.0 + ranks.gain_per_rank * 5):
		errors.append("refinement: invalid rank table")
	for price: Variant in ranks.prices:
		if not (price is int or price is float) or not is_finite(price) or price < 1 \
				or price > ConfigSchema.MAX_SAFE_COUNT or floorf(price) != price:
			errors.append("refinement: invalid price")
	var bands: Dictionary = objects["progression/cycle_rebirth"]
	if bands.second_factor <= 1.0 or bands.third_factor <= bands.second_factor \
			or bands.third_factor > 100.0:
		errors.append("rebirth: reward bands must increase")
	_gates(records.gates, bands.reward_step, errors)


static func _pairs(records: Dictionary, errors: PackedStringArray) -> void:
	if records.pairs.size() != 5 or records.permissions.size() != 5:
		errors.append("awakening: expected five permissions")
	for column: int in 5:
		var first: String = RUNES[column * 2]
		var second: String = RUNES[column * 2 + 1]
		var id := first + "_" + second
		if not records.pairs.has(id) or records.pairs[id].rune_ids != [first, second] \
				or not records.permissions.has(id):
			errors.append("awakening: invalid opposite pair " + id)
			continue
		var row: Dictionary = records.permissions[id]
		if (row.price == 0) != (id in DEFAULTS) or (row.ts == 1) != (id in DEFAULTS) or row.ts > 10:
			errors.append("awakening: invalid permission " + id)


static func _forms(forms: Dictionary, errors: PackedStringArray) -> void:
	if forms.size() != TEMPLATES.size() or not forms.has_all(TEMPLATES.keys()):
		errors.append("formations: expected all three templates")
		return
	for id: String in forms:
		var row: Dictionary = forms[id]
		if row.slots.size() != 10 or row.effect != EFFECTS[id] or (row.price == 0) != (id == "tu_linh") \
				or row.ts > 10 or row.ts < forms.tu_linh.ts or row.bonus > 1.0:
			errors.append("formations: invalid form " + id)
			continue
		for slot: int in 10:
			if not row.slots[slot] is String or row.slots[slot] != RUNES[TEMPLATES[id][slot]]:
				errors.append("formations: invalid template " + id)
				break


static func _gates(gates: Dictionary, step: BigNumber, errors: PackedStringArray) -> void:
	if gates.size() != 10 or step.compare(BigNumber.parse("1")) <= 0:
		errors.append("rebirth: invalid gate count or reward step")
	var previous := BigNumber.new()
	var previous_reward := 0
	var rows := gates.values()
	for i: int in rows.size():
		var gate: Dictionary = rows[i]
		var second: BigNumber = gate.threshold.mul(step)
		if gate.id != "ts_%d" % (i + 1) or gate.threshold.compare(previous) <= 0 \
				or gate.reward < previous_reward or gate.reward > 1_000_000 \
				or second == null or second.mul(step) == null or gate.subset_size > RUNES.size() \
				or (gate.subset_size == 0) != (gate.subset_ascended == 0) \
				or (gate.subset_size > 0 and gate.subset_ascended <= gate.all_ascended) \
				or gate.requires != {0: "blood", 2: "defaults", 3: "form"}.get(i, "none"):
			errors.append("rebirth: invalid gate " + gate.id)
		previous = gate.threshold
		previous_reward = gate.reward
