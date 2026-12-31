class_name TalentTree
extends VBoxContainer

signal node_selected(id: String)

const ENTRY_ICON := preload("res://assets/ui/icons/mvp2/transcendence.png")
const ICONS := {
	"destruction": preload("res://assets/ui/icons/mvp2/talent_destruction.png"),
	"chronomancer": preload("res://assets/ui/icons/mvp2/talent_chronomancer.png"),
	"necromancer": preload("res://assets/ui/icons/mvp2/talent_necromancer.png"),
	"architect": preload("res://assets/ui/icons/mvp2/talent_architect.png"),
}
const TINTS := {
	"destruction": Color("#fa9a9f"), "chronomancer": Color("#88d9fa"),
	"necromancer": Color("#91e3fd"), "architect": Color("#e2a0fa"),
}
const MUTED := Color("#9c90ad")
const GOLD := Color("#f2cc74")

var first_id: String
var _nodes: Dictionary
var _buttons: Dictionary[String, Button] = {}
var _rows: Dictionary[String, Dictionary] = {}
var _links: Dictionary[String, ColorRect] = {}


func configure(nodes: Dictionary, branch: String, effect_text: Callable) -> void:
	_nodes = nodes
	add_theme_constant_override(&"separation", 0)
	var prerequisite := ""
	while true:
		var id := _successor(branch, prerequisite)
		if id.is_empty():
			break
		if _buttons.is_empty():
			first_id = id
		else:
			_add_link(id)
		_add_node(id, branch, effect_text)
		prerequisite = id


func _successor(branch: String, prerequisite: String) -> String:
	for id: String in _nodes:
		var node: Dictionary = _nodes[id]
		if node.branch == branch and node.prerequisite == prerequisite:
			return id
	return ""


func _add_link(id: String) -> void:
	var link := ColorRect.new()
	link.mouse_filter = MOUSE_FILTER_IGNORE
	link.custom_minimum_size = Vector2(2, 7)
	var inset := MarginContainer.new()
	inset.add_theme_constant_override(&"margin_left", 27)
	link.size_flags_horizontal = SIZE_SHRINK_BEGIN
	inset.add_child(link)
	add_child(inset)
	_links[id] = link


func _add_node(id: String, branch: String, effect_text: Callable) -> void:
	var button := UiParts.button("")
	button.name = id
	button.theme_type_variation = &"OrbitEffectChip"
	button.custom_minimum_size.y = 56
	button.pressed.connect(node_selected.emit.bind(id))
	add_child(button)
	var row := UiParts.row(button, 7)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	row.offset_left = 6
	row.offset_right = -9

	var portrait := RunePortrait.new()
	portrait.texture = ICONS[branch]
	portrait.rim = TINTS[branch]
	portrait.custom_minimum_size = Vector2(44, 44)
	portrait.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(portrait)

	var captions := UiParts.stack(row, 1)
	captions.mouse_filter = MOUSE_FILTER_IGNORE
	captions.size_flags_horizontal = SIZE_EXPAND_FILL
	captions.size_flags_vertical = SIZE_SHRINK_CENTER
	var title := _fitted_label(captions, 15)
	var effect := _fitted_label(captions, 12)
	var state := UiParts.label("✓", 18)
	state.mouse_filter = MOUSE_FILTER_IGNORE
	state.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	state.add_theme_color_override(&"font_color", Color("#a5f68a"))
	row.add_child(state)
	var lock := UiParts.padlock()
	lock.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(lock)

	_buttons[id] = button
	_rows[id] = {"portrait": portrait, "title": title, "effect": effect, "check": state, "lock": lock,
		"effect_text": effect_text, "tint": TINTS[branch]}


func _fitted_label(parent: Container, font_size: int) -> Label:
	var caption := UiParts.label("", font_size)
	caption.mouse_filter = MOUSE_FILTER_IGNORE
	caption.clip_text = true
	caption.resized.connect(func() -> void: UiParts.fit_text(caption, caption.text, font_size))
	parent.add_child(caption)
	return caption


func refresh(view: Dictionary, selected: String) -> void:
	for id: String in _buttons:
		var owned: bool = id in view.owned
		var locked: bool = id != first_id and _nodes[id].prerequisite not in view.owned
		var status := "talent.owned" if owned else ("talent.prerequisite_short" if locked else "talent.available")
		var button := _buttons[id]
		var row: Dictionary = _rows[id]
		var title := tr("talent.node." + id)
		var effect: String = row.effect_text.call(id)
		button.tooltip_text = "%s · %s · %s" % [title, effect, tr(status)]
		button.accessibility_name = button.tooltip_text
		button.theme_type_variation = &"ShopPrice" if id == selected else &"OrbitEffectChip"
		row.portrait.modulate = MUTED if locked else Color.WHITE
		row.title.modulate = GOLD if id == selected else (MUTED if locked else Color.WHITE)
		row.effect.modulate = MUTED if locked else Color.WHITE
		row.check.visible = owned
		row.lock.visible = locked
		UiParts.fit_text(row.title, title, 15)
		UiParts.fit_text(row.effect, effect, 12)
		if _links.has(id):
			_links[id].color = Color(MUTED, 0.65) if locked else row.tint
