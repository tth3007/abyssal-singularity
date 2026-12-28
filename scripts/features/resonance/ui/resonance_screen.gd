class_name ResonanceScreen
extends VBoxContainer

signal links_requested(links: Array[String])

var _pairs: Array
var _capacity: int
var _runes: Dictionary
var _title: Label
var _count: Label
var _rows: Dictionary[String, ResonancePairRow] = {}
var _links: Array[String] = []


func configure(catalog: Dictionary, runes: Array[Dictionary]) -> void:
	_pairs = catalog.resonance_pairs
	_capacity = catalog.max_resonance_links
	for rune: Dictionary in runes:
		_runes[rune.id] = rune


func _ready() -> void:
	var intro := UiParts.row(self)
	intro.add_child(UiParts.icon(preload("res://assets/ui/icons/resonance.png"), 32))
	_title = UiParts.wrapped("", 19)
	intro.add_child(_title)
	_count = UiParts.label("", 13)
	intro.add_child(_count)
	for pair: Dictionary in _pairs:
		var row := ResonancePairRow.new()
		row.name = pair.id
		row.pair = pair
		row.first = _runes[pair.rune_ids[0]]
		row.second = _runes[pair.rune_ids[1]]
		row.pressed.connect(_toggle.bind(pair.id))
		add_child(row)
		_rows[pair.id] = row


func refresh(view: Dictionary) -> void:
	_links.assign(view.resonance_links)
	_title.text = tr("feature.resonance")
	_count.text = tr("resonance.slots") % [_links.size(), _capacity]
	for id: String in _rows:
		_rows[id].refresh(view.pair_states[id], view.active, view.reduced_motion)


func _toggle(id: String) -> void:
	var next := _links.duplicate()
	if next.has(id):
		next.erase(id)
	else:
		next.append(id)
	links_requested.emit(next)
