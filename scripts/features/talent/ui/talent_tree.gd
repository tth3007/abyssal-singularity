class_name TalentTree
extends VBoxContainer

signal node_selected(id: String)

const ENTRY_ICON := preload("res://assets/ui/icons/mvp2/transcendence.png")
const ATLAS := preload("res://assets/ui/icons/mvp2/talent_co_an_atlas.png")
const SELECTION_RIM := preload("res://assets/ui/concept/medallion_rim.png")
const BRANCHES := ["destruction", "chronomancer", "necromancer", "architect"]
const NODE_ROWS := [
	["huyet_no", "thoi_luu", "tu_hon", "khac_an"],
	["cuong_nang", "gia_toc", "nhiep_hon", "hu_khong_phap"],
	["thien_pha", "thoi_vuc", "van_hon", "thien_luat"],
	["than_pha", "vinh_hang", "luan_hoi", "thien_luat_vo_cuc"],
]
const TINTS := {
	"destruction": Color("#fa7d98"), "chronomancer": Color("#88d9fa"),
	"necromancer": Color("#66e5cf"), "architect": Color("#e2a0fa"),
}
const MUTED := Color("#7c7188")
const GOLD := Color("#f2cc74")
const NODE_SIZE := 54
const ATLAS_CELL := 256
static var _textures: Dictionary[String, AtlasTexture] = {}

var first_id: String
var branch: String
var heading: Label
var _nodes: Dictionary
var _buttons: Dictionary[String, Button] = {}
var _rows: Dictionary[String, Dictionary] = {}
var _links: Dictionary[String, ColorRect] = {}


static func node_texture(id: String) -> AtlasTexture:
	if not _textures.has(id):
		for row: int in NODE_ROWS.size():
			var column: int = NODE_ROWS[row].find(id)
			if column >= 0:
				var icon := AtlasTexture.new()
				icon.atlas = ATLAS
				icon.region = Rect2(column * ATLAS_CELL, row * ATLAS_CELL, ATLAS_CELL, ATLAS_CELL)
				icon.filter_clip = true
				_textures[id] = icon
				break
	return _textures.get(id)


func configure(nodes: Dictionary, branch_id: String, effect_text: Callable) -> void:
	_nodes = nodes
	branch = branch_id
	add_theme_constant_override(&"separation", 0)
	size_flags_horizontal = SIZE_EXPAND_FILL
	heading = UiParts.label("", 12)
	heading.custom_minimum_size.y = 26
	heading.clip_text = true
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.add_theme_color_override(&"font_color", TINTS[branch])
	add_child(heading)
	add_child(UiParts.thin_rule())
	var gap := Control.new()
	gap.custom_minimum_size.y = 4
	add_child(gap)
	var prerequisite := ""
	while true:
		var id := _successor(branch, prerequisite)
		if id.is_empty():
			break
		if _buttons.is_empty():
			first_id = id
		else:
			_add_link(id)
		_add_node(id, effect_text)
		prerequisite = id


func _successor(branch_id: String, prerequisite: String) -> String:
	for id: String in _nodes:
		var node: Dictionary = _nodes[id]
		if node.branch == branch_id and node.prerequisite == prerequisite:
			return id
	return ""


func _add_link(id: String) -> void:
	var link := ColorRect.new()
	link.mouse_filter = MOUSE_FILTER_IGNORE
	link.custom_minimum_size = Vector2(3, 18)
	link.size_flags_horizontal = SIZE_SHRINK_CENTER
	add_child(link)
	_links[id] = link


func _add_node(id: String, effect_text: Callable) -> void:
	var button := Button.new()
	button.name = id
	button.custom_minimum_size = Vector2(NODE_SIZE, NODE_SIZE)
	button.size_flags_horizontal = SIZE_SHRINK_CENTER
	var empty := StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		button.add_theme_stylebox_override(state, empty)
	button.pressed.connect(node_selected.emit.bind(id))
	add_child(button)

	var portrait := _icon(button, node_texture(id), 2)
	var selection := _icon(button, SELECTION_RIM, 0)
	selection.modulate = GOLD
	selection.hide()
	var check := UiParts.label("✓", 13)
	check.mouse_filter = MOUSE_FILTER_IGNORE
	check.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	check.add_theme_color_override(&"font_color", Color("#a5f68a"))
	_badge(button, check)
	var lock := UiParts.padlock()
	_badge(button, lock)
	_buttons[id] = button
	_rows[id] = {"portrait": portrait, "selection": selection, "check": check, "lock": lock,
		"effect_text": effect_text}


func _icon(parent: Control, texture: Texture2D, inset: int) -> TextureRect:
	var node := TextureRect.new()
	node.mouse_filter = MOUSE_FILTER_IGNORE
	node.texture = texture
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	parent.add_child(node)
	node.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	node.offset_left = inset
	node.offset_top = inset
	node.offset_right = -inset
	node.offset_bottom = -inset
	return node


func _badge(parent: Control, badge: Control) -> void:
	parent.add_child(badge)
	badge.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
	badge.offset_left = -16
	badge.offset_top = -16
	badge.offset_right = 0
	badge.offset_bottom = 0


func refresh(view: Dictionary, selected: String) -> void:
	heading.text = tr("talent.branch.short." + branch)
	heading.accessibility_name = tr("talent.branch." + branch)
	heading.tooltip_text = heading.accessibility_name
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
		row.portrait.modulate = MUTED if locked else Color.WHITE
		row.selection.visible = id == selected
		row.check.visible = owned
		row.lock.visible = locked
		if _links.has(id):
			_links[id].color = Color(TINTS[branch], 0.30 if locked else 1.0)
