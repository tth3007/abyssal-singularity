class_name AwakeningCodec
extends RefCounted

var _config: AwakeningConfig


func _init(catalog: ConfigCatalog) -> void:
	_config = catalog.awakening


func restore(state: GameState, row: Variant) -> bool:
	var build := AwakeningState.new()
	var fields := build.snapshot().keys()
	if not row is Dictionary or row.size() != fields.size() or not row.has_all(fields):
		return false
	if not _count(row.ts) or row.ts > state.rebirth_count or not _count(row.revision) \
			or not _strings(row.diagnostics) or not row.legacy_payload is String \
			or not row.diagnostics.is_empty() or not row.legacy_payload.is_empty():
		return false
	build.ts = int(row.ts)
	build.revision = int(row.revision)
	if not _pairs(build, row, state) or not _forms(build, row) or not _ranks(build, row.ranks, state):
		return false
	state.awakening = build
	return true


func _pairs(build: AwakeningState, row: Dictionary, state: GameState) -> bool:
	if row.legacy_pairs != [] or not _unique(row.purchased_pairs, _config.pairs):
		return false
	for id: String in row.purchased_pairs:
		if build.owns_pair(_config, id) or build.ts < _config.pairs[id].ts:
			return false
		build.purchased_pairs.append(id)
	for id: String in state.resonance_links:
		if not build.owns_pair(_config, id):
			return false
	return true


func _forms(build: AwakeningState, row: Dictionary) -> bool:
	var target := _config.forms.tu_linh.slots
	if not _unique(row.purchased_forms, _config.forms) or not row.selected is String \
			or not _strings(row.slots) or row.slots.size() != target.size():
		return false
	for id: String in target:
		if not row.slots.has(id):
			return false
	for id: String in row.purchased_forms:
		if _config.forms[id].price == 0 or build.ts < _config.forms[id].ts:
			return false
		build.purchased_forms.append(id)
	if row.selected != "tu_linh" and not build.can_select(_config, row.selected):
		return false
	build.selected = row.selected
	build.slots.assign(row.slots)
	return true


func _ranks(build: AwakeningState, ranks: Variant, state: GameState) -> bool:
	if not ranks is Dictionary:
		return false
	for id: String in ranks:
		if not state.runes.has(id) or not _count(ranks[id]) or ranks[id] > _config.rank_prices.size() \
				or (ranks[id] > 0 and build.ts < _config.rank_ts):
			return false
		build.ranks[id] = int(ranks[id])
	return true


func _strings(values: Variant) -> bool:
	if not values is Array:
		return false
	for value: Variant in values:
		if not value is String:
			return false
	return true


func _unique(values: Variant, allowed: Dictionary) -> bool:
	if not _strings(values):
		return false
	var seen := {}
	for id: String in values:
		if not allowed.has(id) or seen.has(id):
			return false
		seen[id] = true
	return true


func _count(value: Variant) -> bool:
	return (value is int or value is float) and value >= 0 and value < BigNumber.EXACT_FLOAT_LIMIT \
		and floorf(value) == value
