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

var _nodes: Dictionary
var _buttons: Dictionary[String, Button] = {}
var _headings: Dictionary[String, Label] = {}
var _tiers: Dictionary[String, int] = {}


func configure(nodes: Dictionary) -> void:
	_nodes = nodes
	custom_minimum_size.y = 356
	resized.connect(_layout)
	_add_node(ROOT, 0)
	for branch: String in DIRECTIONS:
		var label := UiParts.label("", 14)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.clip_text = true
		label.theme_type_variation = &"GildedHeading"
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
	button.custom_minimum_size = Vector2(44, 44)
	button.icon = ICONS[_nodes[id].branch]
	button.expand_icon = true
	button.add_theme_constant_override(&"icon_max_width", 36 if id == ROOT else 25)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.pressed.connect(node_selected.emit.bind(id))
	add_child(button)
	_buttons[id] = button
	_tiers[id] = tier


func refresh(view: Dictionary, selected: String) -> void:
	for branch: String in _headings:
		var label := _headings[branch]
		UiParts.fit_text(label, tr("talent.branch." + branch), 14)
	for id: String in _buttons:
		var button := _buttons[id]
		var owned: bool = id in view.owned
		var locked: bool = id != ROOT and _nodes[id].prerequisite not in view.owned
		var status := "talent.owned" if owned else ("talent.prerequisite_short" if locked else "talent.available")
		button.theme_type_variation = &"ShopPrice" if id == selected or owned else &"OrbitEffectChip"
		button.modulate = Color(0.70, 0.64, 0.75) if locked else Color.WHITE
		button.text = "✓" if owned else (str(_tiers[id]) if id != ROOT else "")
		button.tooltip_text = "%s · %s" % [tr("talent.node." + id), tr(status)]
		button.accessibility_name = button.tooltip_text
	_layout()


func _layout() -> void:
	var center := size * 0.5
	for id: String in _buttons:
		var direction: Vector2 = DIRECTIONS.get(_nodes[id].branch, Vector2.ZERO)
		var offset := direction * Vector2(maxf(26.0, (center.x - 24.0) / 4.0), 33.0) * _tiers[id]
		var button := _buttons[id]
		button.size = Vector2(44, 44)
		button.position = center + offset - button.size * 0.5
	for branch: String in _headings:
		var heading := _headings[branch]
		var direction: Vector2 = DIRECTIONS[branch]
		heading.size = Vector2(center.x, 22)
		heading.position = Vector2(0 if direction.x < 0 else center.x, 0 if direction.y < 0 else size.y - 22)
	queue_redraw()


func _draw() -> void:
	for id: String in _buttons:
		if id == ROOT:
			continue
		var button := _buttons[id]
		var parent := _buttons[_nodes[id].prerequisite]
		draw_dashed_line(parent.position + parent.size * 0.5, button.position + button.size * 0.5,
			Color("#9b78bc"), 2.0, 4.0, true, true)
