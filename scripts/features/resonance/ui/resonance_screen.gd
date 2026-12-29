class_name ResonanceScreen
extends PanelContainer

signal links_requested(links: Array[String])

var _pairs: Array
var _capacity: int
var _runes: Dictionary
var _title: Label
var _intro: Label
var _count: Label
var _note: Label
var _rows: Dictionary[String, ResonancePairRow] = {}
var _links: Array[String] = []


func configure(catalog: Dictionary, runes: Array[Dictionary]) -> void:
	_pairs = catalog.resonance_pairs
	_capacity = catalog.max_resonance_links
	for rune: Dictionary in runes:
		_runes[rune.id] = rune


func _ready() -> void:
	theme_type_variation = &"ProgressionPanel"
	size_flags_vertical = SIZE_EXPAND_FILL
	var body := UiParts.stack(self, 7)
	var heading := UiParts.row(body, 8)
	UiParts.nebula_heading(heading)
	heading.add_child(UiParts.icon(preload("res://assets/ui/icons/nav_resonance.png"), 68))
	var copy := UiParts.stack(heading, 1)
	copy.size_flags_horizontal = SIZE_EXPAND_FILL
	copy.size_flags_vertical = SIZE_SHRINK_CENTER
	_title = UiParts.wrapped("", 23)
	_title.theme_type_variation = &"GildedHeading"
	copy.add_child(_title)
	_intro = UiParts.wrapped("", 12, true)
	copy.add_child(_intro)
	var slots := PanelContainer.new()
	slots.theme_type_variation = &"CompactPanel"
	slots.size_flags_vertical = SIZE_SHRINK_CENTER
	heading.add_child(slots)
	_count = UiParts.label("", 16)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	slots.add_child(_count)
	_build_rows(body)
	_note = UiParts.wrapped("", 12, true)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(_note)


func _build_rows(body: VBoxContainer) -> void:
	for pair: Dictionary in _pairs:
		var row := ResonancePairRow.new()
		row.name = pair.id
		row.pair = pair
		row.first = _runes[pair.rune_ids[0]]
		row.second = _runes[pair.rune_ids[1]]
		row.pressed.connect(_toggle.bind(pair.id))
		body.add_child(row)
		_rows[pair.id] = row


func refresh(view: Dictionary) -> void:
	_links.assign(view.resonance_links)
	_title.text = tr("feature.resonance")
	_intro.text = tr("resonance.choose_pairs") % _capacity
	_count.text = "%d / %d" % [_links.size(), _capacity]
	_count.accessibility_name = tr("resonance.slots") % [_links.size(), _capacity]
	_note.text = tr("resonance.activation_note")
	for id: String in _rows:
		_rows[id].refresh(view.pair_states[id], view.active, view.reduced_motion, view.runes)


func _toggle(id: String) -> void:
	var next := _links.duplicate()
	if next.has(id):
		next.erase(id)
	else:
		next.append(id)
	links_requested.emit(next)
