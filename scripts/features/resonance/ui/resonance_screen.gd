class_name ResonanceScreen
extends VBoxContainer

signal links_requested(links: Array[String])

var _pairs: Array
var _capacity: int
var _runes: Dictionary
var _permissions: Dictionary
var _count: Label
var _note: Label
var _rows: Dictionary[String, ResonancePairRow] = {}
var _links: Array[String] = []
var _pair_states: Dictionary


func configure(catalog: Dictionary, runes: Array[Dictionary]) -> void:
	_pairs = catalog.resonance_pairs.duplicate()
	# Keep the catalog order for gameplay; place the second default pair beside the first in this view.
	var light_nature := _pairs.find_custom(func(pair: Dictionary) -> bool: return pair.id == "light_nature")
	if light_nature > 1:
		var pair: Dictionary = _pairs.pop_at(light_nature)
		_pairs.insert(1, pair)
	_permissions = catalog.awakening.get("pairs", {})
	_capacity = catalog.max_resonance_links
	for rune: Dictionary in runes:
		_runes[rune.id] = rune


func _ready() -> void:
	add_theme_constant_override(&"separation", 4)
	var body := self
	var slots := OrnamentalTextSeparator.new()
	slots.framed = true
	body.add_child(slots)
	_count = slots.label
	_build_rows(body)
	var hint := OrnamentalTextSeparator.new()
	hint.font_size = 12
	body.add_child(hint)
	_note = hint.label


func _build_rows(body: VBoxContainer) -> void:
	for pair: Dictionary in _pairs:
		var row := ResonancePairRow.new()
		row.name = pair.id
		row.pair = pair.merged(_permissions.get(pair.id, {}))
		row.first = _runes[pair.rune_ids[0]]
		row.second = _runes[pair.rune_ids[1]]
		row.pressed.connect(_toggle.bind(pair.id))
		body.add_child(row)
		_rows[pair.id] = row


func refresh(view: Dictionary) -> void:
	_links.assign(view.resonance_links)
	_pair_states = view.pair_states

	_count.text = tr("resonance.slots") % [_links.size(), _capacity]
	_note.text = tr("resonance.activation_note")
	for id: String in _rows:
		_rows[id].refresh(_pair_states[id], view.active, view.reduced_motion, view.runes)


func _toggle(id: String) -> void:
	var next := _links.duplicate()
	if next.has(id):
		next.erase(id)
	else:
		var replaced: String = _pair_states[id].replace
		if not replaced.is_empty():
			next.erase(replaced)
		next.append(id)
	links_requested.emit(next)
