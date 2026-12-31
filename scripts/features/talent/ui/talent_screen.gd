class_name TalentScreen
extends VBoxContainer

signal closed
signal purchase_requested(quote: TalentQuote)
signal respec_requested(quote: TalentQuote)

const POINT := preload("res://assets/ui/icons/mvp2/talent_point.png")

var _game: GameManagerNode
var _nodes: Dictionary
var _view: Dictionary
var _active := false
var _selected := TalentTree.ROOT
var _purchase_quote: TalentQuote
var _respec_quote: TalentQuote
var _points: Label
var _heading: Label
var _tree: TalentTree
var _scroll: ScrollContainer
var _close: Button
var _error: Label
var _icon: TextureRect
var _title: Label
var _effect: Label
var _before_label: Label
var _after_label: Label
var _before: Label
var _after: Label
var _purchase: Button
var _respec: Button


func configure(game: GameManagerNode, nodes: Dictionary) -> void:
	_game = game
	_nodes = nodes


func _ready() -> void:
	size_flags_horizontal = SIZE_EXPAND_FILL
	add_theme_constant_override(&"separation", 4)
	var page := UiParts.stack(UiParts.compact_inset(UiParts.page_frame(self, true)), 4)
	var header := UiParts.row(page, 4)
	var spacer := Control.new()
	spacer.custom_minimum_size.x = 48
	header.add_child(spacer)
	var heading := Control.new()
	heading.size_flags_horizontal = SIZE_EXPAND_FILL
	header.add_child(heading)
	_heading = UiParts.page_heading(heading, TalentTree.ICONS.root)
	_close = UiParts.close_button()
	_close.name = "CloseTalent"
	_close.pressed.connect(closed.emit)
	header.add_child(_close)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.follow_focus = true
	_scroll.scroll_deadzone = 8
	page.add_child(_scroll)
	var body := UiParts.stack(_scroll, 4)
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	var balance := UiParts.row(body, 6)
	balance.alignment = BoxContainer.ALIGNMENT_CENTER
	balance.add_child(UiParts.icon(POINT, 22))
	_points = UiParts.label("", 15)
	_points.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	balance.add_child(_points)
	_respec = UiParts.button("")
	_respec.theme_type_variation = &"CompactConfirm"
	_respec.custom_minimum_size.y = 44
	_respec.pressed.connect(func() -> void: respec_requested.emit(_respec_quote))
	balance.add_child(_respec)
	_tree = TalentTree.new()
	body.add_child(_tree)
	_tree.configure(_nodes)
	_tree.node_selected.connect(_select)
	_build_detail(body)


func _build_detail(body: VBoxContainer) -> void:
	var detail := UiParts.stack(UiParts.compact_inset(UiParts.page_frame(body)), 3)
	var row := UiParts.row(detail, 8)
	row.custom_minimum_size.y = 56
	_icon = UiParts.icon(null, 39)
	row.add_child(_icon)
	var captions := UiParts.stack(row, 1)
	captions.size_flags_horizontal = SIZE_EXPAND_FILL
	_title = UiParts.label("", 15)
	_title.theme_type_variation = &"GildedHeading"
	captions.add_child(_title)
	_effect = UiParts.wrapped("", 13)
	captions.add_child(_effect)
	var columns := UiParts.row(detail, 3)
	columns.add_child(UiParts.icon(POINT, 22))
	var current := UiParts.stack(columns, 0)
	var next := UiParts.stack(columns, 0)
	for column: VBoxContainer in [current, next]:
		column.size_flags_horizontal = SIZE_EXPAND_FILL
	_before_label = _cell(current)
	_before = _cell(current)
	_after_label = _cell(next)
	_after = _cell(next)
	_purchase = UiParts.button("")
	_purchase.theme_type_variation = &"CompactAction"
	_purchase.custom_minimum_size.y = 44
	_purchase.pressed.connect(func() -> void: purchase_requested.emit(_purchase_quote))
	detail.add_child(_purchase)
	_error = UiParts.wrapped("", 13)
	_error.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_error.add_theme_color_override(&"font_color", get_theme_color(&"danger", &"ShellTokens"))
	_error.hide()
	detail.add_child(_error)


func _cell(parent: VBoxContainer) -> Label:
	var label := UiParts.label("", 13)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label


func _select(id: String) -> void:
	_selected = id
	show_error("")
	refresh(_view, _active)


func refresh(view: Dictionary, active: bool) -> void:
	_view = view
	_active = active
	_heading.text = tr("nav.talent")
	_close.accessibility_name = tr("action.close")
	_points.text = tr("talent.points") % [view.available, view.budget]
	_respec_quote = _game.preview_talent("respec")
	_respec.text = tr("talent.respec")
	_respec.disabled = not active or not _respec_quote.ok
	_tree.refresh(view, _selected)
	var node: Dictionary = _nodes[_selected]
	_title.text = tr("talent.node." + _selected)
	_effect.text = _effect_text(node)
	_icon.texture = TalentTree.ICONS[node.branch]
	_before_label.text = tr("talent.current")
	_after_label.text = tr("talent.next")
	var comparison: Array = view.comparisons[_selected]
	_before.text = _formatted(comparison[0])
	var increase: bool = comparison[1] > comparison[0]
	_after.text = ("↑ " if increase else "") + _formatted(comparison[1])
	_after.add_theme_color_override(&"font_color", get_theme_color(
		&"success" if increase else &"font_color", &"ShellTokens" if increase else &"Label"))
	_purchase_quote = _game.preview_talent("purchase", _selected)
	_purchase.disabled = not active or not _purchase_quote.ok
	if _selected in view.owned:
		_purchase.text = tr("talent.owned")
	elif _selected != TalentTree.ROOT and node.prerequisite not in view.owned:
		_purchase.text = tr("talent.prerequisite") % tr("talent.node." + node.prerequisite)
	else:
		_purchase.text = tr("talent.purchase" if view.available > 0 else "talent.no_points")
	_purchase.accessibility_name = _purchase.text


func reset_viewport() -> void:
	_scroll.scroll_vertical = 0
	show_error("")


func show_error(message: String) -> void:
	_error.text = message
	_error.visible = not message.is_empty()


func _formatted(value: float) -> String:
	var formatted := ("%.3f" % value).rstrip("0").rstrip(".")
	return UiParts.localized_decimal(formatted)


func _effect_text(node: Dictionary) -> String:
	var format := tr("talent.effect." + _selected)
	if node.branch == "architect":
		var value := _formatted(node.value)
		return format % value if node.condition == 0 else format % [value, _formatted(node.value * node.condition)]
	var percent := roundi(node.value * 100.0)
	if node.condition > 0 and node.branch in ["chronomancer", "necromancer"]:
		return format % [percent, node.condition]
	return format % percent
