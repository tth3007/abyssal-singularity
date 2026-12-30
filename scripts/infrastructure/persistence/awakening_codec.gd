class_name AwakeningCodec
extends RefCounted

var _config: AwakeningConfig
var _limit: int


func _init(catalog: ConfigCatalog) -> void:
	_config = catalog.awakening
	_limit = catalog.max_resonance_links


# Preserve even unrepresentable numbers and malformed nested entries verbatim.
# Only scan parsed v0/v1 documents. Skip quoted punctuation and nested values.
func legacy_range(text: String) -> Vector2i:
	var key := RegEx.create_from_string(r'"resonance_links"\s*:\s*').search(text)
	if key == null:
		return Vector2i()
	var start := key.get_end()
	var depth := 0
	var tokens := RegEx.create_from_string(r'"(?:\\.|[^"\\])*"|[\[\]{},]')
	for token: RegExMatch in tokens.search_all(text, start):
		var value := token.get_string()
		if depth == 0 and value in [",", "}"]:
			return Vector2i(start, token.get_start())
		if value in ["[", "{"]:
			depth += 1
		elif value in ["]", "}"]:
			depth -= 1
	return Vector2i()


func migrate(data: Dictionary, payload: String) -> void:
	var source: Variant = data.resonance_links
	var build := AwakeningState.new(_config)
	var history: Variant = data.get("lifetime")
	var count: Variant = history.get("rebirth_count") if history is Dictionary else null
	if not source is Array:
		build.diagnostics.append("invalid_container")
	else:
		for i: int in source.size():
			var id: Variant = source[i]
			if not id is String or not _config.pairs.has(id):
				build.diagnostics.append("invalid_id:%d" % i)
			elif not _count(count) or count == 0:
				build.diagnostics.append("locked:%d" % i)
			elif id in build.legacy_pairs:
				build.diagnostics.append("duplicate:%d" % i)
			elif build.legacy_pairs.size() >= _limit:
				build.diagnostics.append("excess:%d" % i)
			else:
				build.legacy_pairs.append(id)
	if not build.diagnostics.is_empty():
		build.legacy_payload = payload if not payload.is_empty() else JSON.stringify(source, "", false, true)
	data.resonance_links = build.legacy_pairs.duplicate()
	data.awakening = build.snapshot()
	data.schema_version = 2


func restore(state: GameState, row: Variant) -> bool:
	var build := AwakeningState.new()
	var fields := build.snapshot().keys()
	if not row is Dictionary or row.size() != fields.size() or not row.has_all(fields):
		return false
	if not _count(row.ts) or row.ts > state.rebirth_count or not _count(row.revision) \
			or not _strings(row.diagnostics) or not row.legacy_payload is String \
			or row.diagnostics.is_empty() != row.legacy_payload.is_empty():
		return false
	build.ts = int(row.ts)
	build.revision = int(row.revision)
	build.diagnostics.assign(row.diagnostics)
	build.legacy_payload = row.legacy_payload
	if not _pairs(build, row, state) or not _forms(build, row) or not _ranks(build, row.ranks, state):
		return false
	state.awakening = build
	return true


func _pairs(build: AwakeningState, row: Dictionary, state: GameState) -> bool:
	if not _unique(row.legacy_pairs, _config.pairs) or row.legacy_pairs.size() > _limit \
			or (not row.legacy_pairs.is_empty() and state.rebirth_count == 0) \
			or not _unique(row.purchased_pairs, _config.pairs):
		return false
	build.legacy_pairs.assign(row.legacy_pairs)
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
