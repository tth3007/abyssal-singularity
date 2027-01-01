class_name SingularityArray
extends VBoxContainer

const ICONS := {
	"income": preload("res://assets/ui/concept/essence.png"),
	"level_cost": preload("res://assets/ui/icons/rune_detail_level.png"),
	"echo_core": preload("res://assets/ui/icons/nav_resonance.png"),
	"soul": preload("res://assets/ui/concept/soul_stones.png"),
	"echo_shop": preload("res://assets/ui/icons/nav_soul_hall.png"),
	"echo_talent": TalentTree.ENTRY_ICON,
	"convergence": preload("res://assets/ui/icons/mvp2/singularity.png"),
}

var _heading := OrnamentalTextSeparator.new()
var _rows: Array[Dictionary] = []
var _list: VBoxContainer


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	add_theme_constant_override(&"separation", 4)
	_heading.font_size = 15
	add_child(_heading)
	_list = UiParts.stack(UiParts.compact_inset(UiParts.page_frame(self), Vector2(10, 8)), 1)


func _build_row(id: String) -> void:
	if not _rows.is_empty():
		_list.add_child(UiParts.diamond_rule(3))
	var row := UiParts.row(_list, 6)
	row.custom_minimum_size.y = 32
	row.size_flags_vertical = SIZE_EXPAND_FILL
	var stage := UiParts.label("", 16)
	stage.custom_minimum_size.x = 24
	stage.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(stage)
	var art := UiParts.icon(ICONS[id], 24)
	row.add_child(art)
	var body := UiParts.stack(row, 1)
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	var caption := UiParts.wrapped("", 12)
	var status := UiParts.label("", 11)
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	body.add_child(caption)
	row.add_child(status)
	var lock := UiParts.padlock()
	lock.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(lock)
	_rows.append({"stage": stage, "art": art, "caption": caption, "status": status, "lock": lock})


func refresh(nodes: Array[Dictionary], quote: BreakthroughQuote) -> void:
	if quote.final_stage <= 0:
		return
	_heading.label.text = tr("singularity.milestones")
	for index: int in nodes.size():
		var node := nodes[index]
		if _rows.size() <= index:
			_build_row(node.id)
		var row := _rows[index]
		row.stage.text = str(node.stage)
		var title := tr("singularity.array." + node.id)
		if node.factor != 1.0:
			title = title % UiParts.coefficient_number(node.factor, false, 2)
		row.caption.text = title
		row.status.text = tr("mastery.state.next") if node.status == "next" else "✓"
		row.status.visible = node.status != "locked"
		row.lock.visible = node.status == "locked"
		row.caption.accessibility_description = tr("mastery.state." + node.status)
		var color := Color("#aaa6c1")
		if node.status == "reached":
			color = Color("#a5f68a")
		elif node.status == "next":
			color = Color("#ffd273")
		row.stage.modulate = color
		row.status.modulate = color
		row.art.modulate = Color("#888499") if node.status == "locked" else Color.WHITE
