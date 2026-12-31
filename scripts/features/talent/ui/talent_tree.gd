class_name TalentTree
extends Control

signal node_selected(id: String)

const ICONS := {
	"root": preload("res://assets/ui/icons/mvp2/transcendence.png"),
	"destruction": preload("res://assets/ui/icons/mvp2/talent_destruction.png"),
	"chronomancer": preload("res://assets/ui/icons/mvp2/talent_chronomancer.png"),
	"necromancer": preload("res://assets/ui/icons/mvp2/talent_necromancer.png"),
	"architect": preload("res://assets/ui/icons/mvp2/talent_architect.png"),
}
const ROOT := "khoi_nguyen"
const DIRECTIONS := {
	"destruction": Vector2(-1, -1), "chronomancer": Vector2(1, -1),
	"necromancer": Vector2(-1, 1), "architect": Vector2(1, 1),
}
const BRANCH_COLORS := {
	"root": Color("#f0bf80"), "destruction": Color("#fa9a9f"), "chronomancer": Color("#88d9fa"),
	"necromancer": Color("#91e3fd"), "architect": Color("#e2a0fa"),
}
const NODE_SIDE := 44.0

var _nodes: Dictionary
var _buttons: Dictionary[String, Button] = {}
var _headings: Dictionary[String, Label] = {}
var _icons: Dictionary[String, TextureRect] = {}
var _badges: Dictionary[String, Label] = {}
var _tiers: Dictionary[String, int] = {}
var _view: Dictionary
var _selected := ROOT


func configure(nodes: Dictionary) -> void:
	_nodes = nodes
	custom_minimum_size.y = 470
	var nebula := UiParts.art(self, preload("res://assets/ui/backgrounds/rune_nebula_cover.tres"), 0.46)
	nebula.show_behind_parent = true
	nebula.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	UiParts.feather_nebula(nebula, Vector2(24, 28))
	resized.connect(_layout)
	_add_node(ROOT, 0)
	for branch: String in DIRECTIONS:
		var label := UiParts.label("", 16)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.clip_text = true
		label.add_theme_color_override(&"font_color", BRANCH_COLORS[branch])
		add_child(label)
		_headings[branch] = label
		var previous := ROOT
		for tier: int in range(1, 5):
			for id: String in nodes:
				if nodes[id].branch == branch and nodes[id].prerequisite == previous:
					_add_node(id, tier)
					previous = id
					break
	_layout()


func _add_node(id: String, tier: int) -> void:
	var button := UiParts.button("")
	button.name = id
	button.custom_minimum_size = Vector2.ONE * (50.0 if id == ROOT else NODE_SIDE)
	button.flat = true
	button.pressed.connect(node_selected.emit.bind(id))
	add_child(button)
	_buttons[id] = button
	_tiers[id] = tier
	var icon := UiParts.icon(ICONS[_nodes[id].branch], 0)
	button.add_child(icon)
	icon.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_icons[id] = icon
	if tier > 0:
		var badge := UiParts.label(str(tier), 14)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.mouse_filter = MOUSE_FILTER_IGNORE
		badge.add_theme_color_override(&"font_outline_color", Color("#130822"))
		badge.add_theme_constant_override(&"outline_size", 6)
		button.add_child(badge)
		badge.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
		badge.offset_left = -10
		badge.offset_right = 10
		badge.offset_top = -19
		badge.offset_bottom = 0
		_badges[id] = badge


func refresh(view: Dictionary, selected: String) -> void:
	_view = view
	_selected = selected
	for branch: String in _headings:
		UiParts.fit_text(_headings[branch], tr("talent.branch." + branch), 16)
	for id: String in _buttons:
		var button := _buttons[id]
		var owned: bool = id in view.owned
		var locked: bool = id != ROOT and _nodes[id].prerequisite not in view.owned
		var status := "talent.owned" if owned else ("talent.prerequisite_short" if locked else "talent.available")
		_icons[id].modulate = Color("#b8a9c5") if locked else Color.WHITE
		if _badges.has(id):
			_badges[id].add_theme_color_override(&"font_color", Color("#a2f594") if owned else Color("#f9e9ff"))
		button.tooltip_text = "%s · %s" % [tr("talent.node." + id), tr(status)]
		button.accessibility_name = button.tooltip_text
	queue_redraw()


func _layout() -> void:
	var center := size * 0.5
	var spread := Vector2(maxf(1.0, (center.x - NODE_SIDE * 0.5 - 3.0) / 4.0), 47.0)
	for id: String in _buttons:
		var direction: Vector2 = DIRECTIONS.get(_nodes[id].branch, Vector2.ZERO)
		var button := _buttons[id]
		button.size = button.custom_minimum_size
		button.position = center + direction * spread * _tiers[id] - button.size * 0.5
	for branch: String in _headings:
		var heading := _headings[branch]
		var direction: Vector2 = DIRECTIONS[branch]
		heading.size = Vector2(center.x, 23)
		heading.position = Vector2(0 if direction.x < 0 else center.x, 0 if direction.y < 0 else size.y - 23)
		UiParts.fit_text(heading, heading.text, 16)
	queue_redraw()


func _draw() -> void:
	for id: String in _buttons:
		var button := _buttons[id]
		var point := button.position + button.size * 0.5
		var tint: Color = BRANCH_COLORS[_nodes[id].branch]
		if id != ROOT:
			var parent := _buttons[_nodes[id].prerequisite]
			var start := parent.position + parent.size * 0.5
			draw_line(start, point, Color(tint, 0.24), 4.0, true)
			draw_dashed_line(start, point, Color(tint, 0.85), 1.4, 3.0, true, true)
		var owned: bool = id in _view.get("owned", [])
		if id == _selected or owned:
			draw_rect(button.get_rect().grow(1), Color("#c0ff9e") if owned else tint, false, 1.5, true)
