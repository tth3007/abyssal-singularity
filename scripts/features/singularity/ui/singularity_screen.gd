class_name SingularityScreen
extends PanelContainer

signal requested

var _wallet: Button
var _help: Label
var _title: Label
var _count: Label
var _cycle: Label
var _current: Label
var _required: Label
var _progress := CosmicProgress.new()
var _reward: Label
var _after: Label
var _action: Button
var _hint: Label


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	theme_type_variation = &"ProgressionPanel"
	size_flags_vertical = SIZE_EXPAND_FILL
	var body := UiParts.stack(self, 6)
	_wallet = UiParts.button("")
	_wallet.theme_type_variation = &"ResourceWallet"
	_wallet.icon = get_theme_icon(&"matter", &"Singularity")
	_wallet.expand_icon = true
	_wallet.add_theme_constant_override(&"icon_max_width", 28)
	_wallet.add_theme_font_size_override(&"font_size", 16)
	_wallet.custom_minimum_size.y = 38
	body.add_child(_wallet)
	_help = UiParts.wrapped("", 13)
	_help.hide()
	body.add_child(_help)
	_wallet.pressed.connect(func() -> void: _help.visible = not _help.visible)
	_build_core(body)
	_build_gates(body)
	_build_reward(body)
	_action = UiParts.button("")
	_action.theme_type_variation = &"RuneDetailAction"
	_action.add_theme_font_size_override(&"font_size", 18)
	_action.pressed.connect(requested.emit)
	body.add_child(_action)
	_hint = UiParts.wrapped("", 13, true)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(_hint)


func _build_core(body: VBoxContainer) -> void:
	var hero := Control.new()
	hero.custom_minimum_size.y = 152
	hero.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(hero)
	var sky := UiParts.art(hero, preload("res://assets/ui/backgrounds/rune_nebula_cover.tres"), 0.8)
	sky.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	UiParts.feather_nebula(sky, Vector2(12, 16))
	var core := AtlasTexture.new()
	core.atlas = get_theme_icon(&"core", &"Singularity")
	core.region = Rect2(22, 25, 212, 206)
	core.filter_clip = true
	var art := UiParts.art(hero, core, 1.0)
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.offset_bottom = -4
	UiParts.feather_nebula(art, Vector2(28, 28))
	_title = UiParts.label("", 24)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(_title)
	_count = UiParts.label("", 14)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(_count)


func _build_gates(body: VBoxContainer) -> void:
	var box := UiParts.stack(UiParts.compact_inset(UiParts.page_frame(body)), 4)
	var cycle := UiParts.row(box)
	cycle.custom_minimum_size.y = 56
	cycle.add_child(UiParts.icon(ResetPreview.REBIRTH_ICON, 40))
	_cycle = _stat(cycle, "singularity.cycle")
	box.add_child(UiParts.diamond_rule())
	var requirements := UiParts.stack(box, 2)
	requirements.custom_minimum_size.y = 56
	requirements.alignment = BoxContainer.ALIGNMENT_CENTER
	_current = _stat(UiParts.row(requirements), "singularity.current")
	_required = _stat(UiParts.row(requirements), "singularity.required")
	_progress.custom_minimum_size.y = 12
	box.add_child(_progress)


func _stat(row: HBoxContainer, key: String) -> Label:
	var name_label := UiParts.label(key, 14)
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(name_label)
	var value := UiParts.label("", 15)
	value.clip_text = true
	value.size_flags_horizontal = SIZE_EXPAND_FILL
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value.resized.connect(func() -> void: UiParts.fit_text(value, value.text, 15))
	row.add_child(value)
	return value


func _build_reward(body: VBoxContainer) -> void:
	var row := UiParts.row(UiParts.compact_inset(UiParts.page_frame(body)), 8)
	row.custom_minimum_size.y = 56
	row.add_child(UiParts.icon(_wallet.icon, 44))
	var amounts := UiParts.stack(row, 2)
	amounts.size_flags_horizontal = SIZE_EXPAND_FILL
	amounts.alignment = BoxContainer.ALIGNMENT_CENTER
	_reward = UiParts.label("", 15)
	_reward.clip_text = true
	_reward.resized.connect(func() -> void: UiParts.fit_text(_reward, _reward.text, 15))
	_reward.modulate = Color("#a5f68a")
	amounts.add_child(_reward)
	_after = UiParts.label("", 13)
	_after.clip_text = true
	_after.resized.connect(func() -> void: UiParts.fit_text(_after, _after.text, 13))
	amounts.add_child(_after)


func refresh(view: Dictionary, quote: BreakthroughQuote) -> void:
	_title.text = tr("layer.singularity")
	_count.text = tr("singularity.count") % view.singularity.count
	_wallet.text = view.singularity.dark_matter
	_wallet.accessibility_name = tr("currency.dark_matter") + " " + _wallet.text
	_help.text = tr("currency.dark_matter") + " · " + tr("singularity.help")
	_wallet.tooltip_text = _help.text
	_action.text = tr("singularity.action")
	_action.disabled = not view.active or not quote.ok
	if quote.threshold.is_empty():
		_hint.text = tr("status.unavailable")
		return
	UiParts.fit_text(_cycle, "%d / %d" % [quote.ts, quote.required_ts], 15)
	UiParts.fit_text(_current, UiParts.compact_number(view.economy.essence), 15)
	UiParts.fit_text(_required, UiParts.compact_number(quote.threshold), 15)
	_progress.display_fraction(quote.fraction)
	var gain := tr("singularity.reward") % ("+" + str(quote.reward)) if quote.ok else tr("currency.dark_matter") + " —"
	UiParts.fit_text(_reward, gain, 15)
	UiParts.fit_text(_after, "%s · %d" % [tr("singularity.after"), quote.balance + quote.reward], 13)
	_after.visible = quote.ok
	_hint.text = tr("singularity.new_cycle" if quote.ok else "singularity.gate")
	if quote.at_boundary:
		_hint.text = tr("singularity.boundary")
	elif quote.error_code == ProgressionResult.Code.NUMERIC_LIMIT:
		_hint.text = ResetPreview.error_text(quote)
	_action.accessibility_description = _hint.text


static func comparison(quote: BreakthroughQuote, icon: Texture2D) -> Dictionary:
	var rows: Array[Array] = [
		ComparisonTable.row("layer.singularity", quote.count, quote.count + 1),
		ComparisonTable.row("currency.dark_matter", quote.balance, quote.balance + quote.reward),
		ComparisonTable.row("singularity.cycle", quote.ts, 0),
	]
	return {"title": TranslationServer.translate("singularity.action"), "icon": icon, "rows": rows,
		"action": "singularity.action", "ready": quote.ok, "divider_after": 2,
		"body": TranslationServer.translate("singularity.reward") % ("+" + str(quote.reward)),
		"summary": [TranslationServer.translate("singularity.reset"), TranslationServer.translate("singularity.keep")]}
