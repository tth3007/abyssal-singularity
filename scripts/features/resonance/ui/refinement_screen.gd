class_name RefinementScreen
extends VBoxContainer

signal action_requested(quote: AwakeningQuote)

var _game: GameManagerNode
var _config: Dictionary
var _runes: Array[Dictionary]
var _slots: Array[AwakeningRuneSlot] = []
var _selected := 0
var _title: Label
var _comparison: ComparisonTable
var _portrait: TextureRect
var _requirement: Label
var _note: Label
var _buy: Button
var _buy_label: Label
var _buy_price: Label
var _buy_icon: TextureRect
var _quote: AwakeningQuote
var _content: VBoxContainer
var _scroll: ScrollContainer
var _dock: CompactRefinementDock
var _compact := false


func configure(game: GameManagerNode, config: Dictionary, runes: Array[Dictionary]) -> void:
	_game = game
	_config = config
	_runes = runes


func _ready() -> void:
	add_theme_constant_override(&"separation", 4)
	size_flags_vertical = SIZE_EXPAND_FILL
	_content = UiParts.stack(self, 4)
	_content.size_flags_horizontal = SIZE_EXPAND_FILL
	for start: int in [0, 5]:
		var row := UiParts.row(_content, 3)
		for column: int in 5:
			var slot := AwakeningRuneSlot.new()
			slot.pressed.connect(_select.bind(start + column))
			row.add_child(slot)
			_slots.append(slot)
	var inset := MarginContainer.new()
	inset.add_theme_constant_override(&"margin_top", 8)
	_content.add_child(inset)
	var detail := UiParts.stack(UiParts.compact_inset(UiParts.page_frame(inset)), 4)
	var title_row := UiParts.row(detail)
	_portrait = UiParts.icon(null, 30)
	title_row.add_child(_portrait)
	_title = UiParts.label("", 16)
	_title.clip_text = true
	_title.size_flags_horizontal = SIZE_EXPAND_FILL
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.resized.connect(func() -> void: UiParts.fit_text(_title, _title.text, 16))
	title_row.add_child(_title)
	_comparison = ComparisonTable.new()
	_comparison.wrap_long_cells = true
	_comparison.caption_ratio = 1.70
	_comparison.column_gap = get_theme_constant(&"spacing_12", &"ShellTokens")
	detail.add_child(_comparison)
	_requirement = UiParts.wrapped("", 13)
	_requirement.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.add_child(_requirement)
	_build_purchase_button(detail)
	var hint := OrnamentalTextSeparator.new()
	hint.font_size = 12
	_content.add_child(hint)
	_note = hint.label
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.scroll_deadzone = 8
	_scroll.follow_focus = true
	add_child(_scroll)
	_scroll.hide()
	_dock = CompactRefinementDock.new()
	add_child(_dock)
	_dock.configure(_buy)


func set_compact(compact: bool) -> void:
	if _compact == compact:
		return
	_compact = compact
	_dock.update(compact)
	_content.reparent(_scroll if compact else self, false)
	if not compact:
		move_child(_content, 0)
	_scroll.visible = compact
	_scroll.scroll_vertical = 0


func _build_purchase_button(detail: VBoxContainer) -> void:
	_buy = UiParts.button("")
	_buy.name = "BuyRefinement"
	_buy.custom_minimum_size = Vector2(200, 44)
	_buy.size_flags_horizontal = SIZE_SHRINK_CENTER
	_buy.theme_type_variation = &"ShopPrice"
	_buy.pressed.connect(func() -> void:
		if not _buy.disabled and _buy.is_visible_in_tree():
			action_requested.emit(_quote))
	detail.add_child(_buy)
	var center := CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	_buy.add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var content := UiParts.row(center, 5)
	content.mouse_filter = MOUSE_FILTER_IGNORE
	_buy_label = UiParts.label("", 14)
	content.add_child(_buy_label)
	_buy_icon = UiParts.icon(AwakeningDisplay.STONES, 19)
	content.add_child(_buy_icon)
	_buy_price = UiParts.label("", 14)
	content.add_child(_buy_price)


func refresh(view: Dictionary) -> void:
	var build: Dictionary = view.get("awakening", {})
	if build.is_empty():
		return
	var cap: int = _config.rank_cap
	for index: int in _slots.size():
		var entry := _runes[index]
		var rank: int = build.ranks.get(entry.id, 0)
		_slots[index].display(entry, "%d/%d" % [rank, cap], view.runes[entry.id].unlocked,
			_selected == index, -1, view.active, view.reduced_motion)
	_refresh_detail(view, build, cap)


func _refresh_detail(view: Dictionary, build: Dictionary, cap: int) -> void:
	var entry := _runes[_selected]
	var rank: int = build.ranks.get(entry.id, 0)
	var ascension: int = view.runes[entry.id].ascension
	_quote = _game.preview_awakening(AwakeningQuote.Action.RANK, entry.id)
	UiParts.fit_text(_title, tr("awakening.rune_rank") % [UiParts.rune_name(entry), rank, cap], 16)
	_portrait.texture = entry.icon
	var next: Variant = _quote.next_rank if rank != cap else null
	var rows: Array[Array] = [
		_gain_row(rank, next),
		ComparisonTable.row("feature.refinement", rank, next),
	]
	var dormant: bool = rank > 0 and (ascension < 1 or build.ts < _config.rank_ts)
	var note := tr("awakening.refinement_dormant" if dormant else "awakening.refinement_hint")
	_comparison.display(rows, 0, {0: note})
	_note.text = tr("awakening.refinement_dormant")
	_note.get_parent().visible = dormant
	_refresh_requirement(ascension, rank == cap)
	_refresh_price(view.active, rank == cap)


func _refresh_requirement(ascension: int, capped: bool) -> void:
	_requirement.visible = not capped
	_requirement.text = "" if capped else tr("awakening.ascension_gate") % [ascension, _quote.next_rank]
	var token := &"success" if ascension >= _quote.next_rank else &"danger"
	_requirement.add_theme_color_override(&"font_color", get_theme_color(token, &"ShellTokens"))


func _refresh_price(active: bool, capped: bool) -> void:
	_buy.disabled = not active or not _quote.ok
	_buy_label.text = tr("action.buy_max" if capped else "feature.refinement")
	_buy_icon.visible = not capped
	_buy_price.visible = not capped
	_buy_price.text = UiParts.wallet_number(BigNumber.parse(str(_quote.price)).serialize())
	_buy.accessibility_name = _buy_label.text if capped else tr("awakening.refine_price") % _quote.price
	_buy.tooltip_text = ResetPreview.error_text(_quote) if not _quote.ok else _buy.accessibility_name
	var tint := _buy.get_theme_color(&"font_disabled_color" if _buy.disabled else &"font_color")
	_buy_label.add_theme_color_override(&"font_color", tint)
	_buy_price.add_theme_color_override(&"font_color", tint)
	_buy_icon.modulate.a = 0.65 if _buy.disabled else 1.0


func _gain_row(rank: int, next: Variant) -> Array:
	var row := ComparisonTable.row("stat.power", _bonus(rank), _bonus(next) if next != null else null)
	row[3] = 1 if next != null else 0
	return row


func _bonus(rank: int) -> String:
	return tr("awakening.percent_bonus") % AwakeningDisplay.percent(rank * _config.gain_per_rank)


func _select(index: int) -> void:
	_selected = index
	refresh(_game.ui_snapshot("x1", "awakening"))
