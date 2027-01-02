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
var _selected: String
var _purchase_quote: TalentQuote
var _respec_quote: TalentQuote
var _points: Label
var _heading: Label
var _trees: Array[TalentTree] = []
var _columns: HBoxContainer
var _scroll: ScrollContainer
var _close: Button
var _error: Label
var _points_hint: Label
var _icon: TextureRect
var _title: Label
var _effect: Label
var _comparison: ComparisonTable
var _purchase: Button
var _respec: Button
var _purchase_parent: VBoxContainer
var _purchase_index := 0
var _dock: VBoxContainer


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
	_heading = UiParts.page_heading(heading, TalentTree.ENTRY_ICON)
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
	_points = UiParts.label("", 15)
	_points.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	balance.add_child(_points)
	_respec = UiParts.button("")
	_respec.theme_type_variation = &"CompactConfirm"
	_respec.custom_minimum_size.y = 44
	_respec.pressed.connect(func() -> void: respec_requested.emit(_respec_quote))
	balance.add_child(_respec)
	_columns = UiParts.row(body, 4)
	_columns.size_flags_horizontal = SIZE_EXPAND_FILL
	for branch: String in TalentTree.BRANCHES:
		var frame := UiParts.page_frame(_columns)
		frame.size_flags_horizontal = SIZE_EXPAND_FILL
		var tree := TalentTree.new()
		tree.configure(_nodes, branch, _effect_text)
		tree.node_selected.connect(_select)
		UiParts.compact_inset(frame, Vector2(6, 6)).add_child(tree)
		_trees.append(tree)
	_columns.resized.connect(_fit_branch_titles)
	_selected = _trees[0].first_id
	_build_detail(body)
	_dock = UiParts.stack(UiParts.compact_inset(UiParts.page_frame(page)), 2)
	_dock.get_parent().get_parent().hide()
	resized.connect(_update_dock)
	_update_dock()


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
	_comparison = ComparisonTable.new()
	detail.add_child(_comparison)
	_purchase = UiParts.button("")
	_purchase.theme_type_variation = &"CompactAction"
	_purchase.custom_minimum_size.y = 44
	_purchase.pressed.connect(func() -> void: purchase_requested.emit(_purchase_quote))
	detail.add_child(_purchase)
	_purchase_parent = detail
	_purchase_index = _purchase.get_index()
	_points_hint = UiParts.wrapped("", 12)
	_points_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_points_hint.modulate = Color("#ffd273")
	detail.add_child(_points_hint)
	_error = UiParts.wrapped("", 13)
	_error.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_error.add_theme_color_override(&"font_color", get_theme_color(&"danger", &"ShellTokens"))
	_error.hide()
	detail.add_child(_error)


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
	_points_hint.visible = view.available <= 0
	_points_hint.text = tr("talent.points_hint") % _game.ui_catalog().talents.unlock_ts
	_respec_quote = _game.preview_talent("respec")
	_respec.text = tr("talent.respec")
	_respec.disabled = not active or not _respec_quote.ok
	for tree: TalentTree in _trees:
		tree.refresh(view, _selected)
	_fit_branch_titles.call_deferred()
	var node: Dictionary = _nodes[_selected]
	_title.text = tr("talent.node." + _selected)
	_effect.text = _effect_text(_selected)
	_icon.texture = TalentTree.node_texture(_selected)
	var comparison: Array = view.comparisons[_selected]
	var stat := "talent.exponent" if node.branch == "architect" else "talent.factor"
	_comparison.display([ComparisonTable.row(stat, comparison[0], comparison[1])])
	_purchase_quote = _game.preview_talent("purchase", _selected)
	_purchase.disabled = not active or not _purchase_quote.ok
	if _selected in view.owned:
		_purchase.text = tr("talent.owned")
	elif not node.prerequisite.is_empty() and node.prerequisite not in view.owned:
		_purchase.text = tr("talent.prerequisite") % tr("talent.node." + node.prerequisite)
	else:
		_purchase.text = tr("talent.purchase" if view.available > 0 else "talent.no_points")
	_purchase.accessibility_name = _purchase.text


func _fit_branch_titles() -> void:
	# All four column labels share one font size and remain on a single line.
	var font_size := 12
	for tree: TalentTree in _trees:
		var label := tree.heading
		while font_size > 8 and UiParts.text_width(label, font_size) > label.size.x:
			font_size -= 1
	for tree: TalentTree in _trees:
		tree.heading.add_theme_font_size_override(&"font_size", font_size)


func reset_viewport() -> void:
	_scroll.scroll_vertical = 0
	show_error("")


func show_error(message: String) -> void:
	_error.text = message
	_error.visible = not message.is_empty()


func _formatted(value: float) -> String:
	return UiParts.coefficient_number(value, true)


func _effect_text(id: String) -> String:
	var node: Dictionary = _nodes[id]
	var format := tr("talent.effect." + id)
	if node.branch == "architect":
		var value := _formatted(node.value)
		return format % value if node.condition == 0 else format % [value, _formatted(node.value * node.condition)]
	var percent := roundi(node.value * 100.0)
	if node.condition > 0 and node.branch in ["chronomancer", "necromancer"]:
		return format % [percent, node.condition]
	return format % percent


func _update_dock() -> void:
	if _dock == null:
		return
	var pin := size.y < 590.0
	var target := _dock if pin else _purchase_parent
	if _purchase.get_parent() != target:
		_purchase.reparent(target, false)
		if not pin:
			_purchase_parent.move_child(_purchase, _purchase_index)
	_dock.get_parent().get_parent().visible = pin
