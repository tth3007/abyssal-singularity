class_name SingularityScreen
extends PanelContainer

signal requested

var _tabs := ProgressionTabs.new()
var _array := SingularityArray.new()
var _wallet: Button
var _header_gain: Label
var _echo: TextureRect
var _eclipse: Label
var _unlock_frame: PanelContainer
var _help: Label
var _title: Label
var _count: Label
var _cycle: Label
var _cycle_rule: Control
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
	var outer := UiParts.stack(self, 4)
	_wallet = UiParts.button("")
	_wallet.theme_type_variation = &"ResourceWallet"
	_wallet.icon = get_theme_icon(&"matter", &"Singularity")
	_wallet.expand_icon = true
	_wallet.add_theme_constant_override(&"icon_max_width", 28)
	_wallet.add_theme_font_size_override(&"font_size", 16)
	_wallet.custom_minimum_size.y = 38
	var header := UiParts.row(outer)
	_wallet.size_flags_horizontal = SIZE_EXPAND_FILL
	header.add_child(_wallet)
	_header_gain = UiParts.label("", 14)
	_header_gain.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_header_gain.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_header_gain.modulate = Color("#a5f68a")
	_header_gain.size_flags_horizontal = SIZE_EXPAND_FILL
	_header_gain.clip_text = true
	_header_gain.resized.connect(func() -> void: UiParts.fit_text(_header_gain, _header_gain.text, 14))
	header.add_child(_header_gain)
	_help = UiParts.wrapped("", 13)
	_help.hide()
	outer.add_child(_help)
	_wallet.pressed.connect(func() -> void: _help.visible = not _help.visible)
	outer.add_child(_tabs)
	var body := VBoxContainer.new()
	body.mouse_filter = MOUSE_FILTER_PASS
	body.add_theme_constant_override(&"separation", 4)
	_tabs.build(["layer.singularity", "nav.singularity_tree"], [body, _array], [0, 0])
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
	_eclipse = UiParts.wrapped("", 15)
	_eclipse.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_eclipse.modulate = Color("#ffd273")
	_unlock_frame = UiParts.page_frame(body)
	UiParts.compact_inset(_unlock_frame).add_child(_eclipse)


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
	_echo = UiParts.art(hero, core, 0.95)
	_echo.flip_h = true
	_echo.anchor_right = 0.62
	_echo.anchor_bottom = 0.76
	_echo.self_modulate = Color(1.8, 0.88, 0.36)
	_echo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	UiParts.feather_nebula(_echo, Vector2(36, 30))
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
	_cycle_rule = UiParts.diamond_rule()
	box.add_child(_cycle_rule)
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
	_action.disabled = not view.active or not quote.ok
	if quote.threshold.is_empty():
		_hint.text = tr("status.unavailable")
		return
	_tabs.refresh(0, view.reduced_motion)
	_array.refresh(view.singularity.milestones, quote)
	_title.text = tr("feature.convergence" if quote.converged else "layer.singularity")
	_echo.visible = quote.converged
	_unlock_frame.visible = view.access.eclipse
	_eclipse.text = tr("singularity.eclipse") % view.singularity.secret_seals
	_cycle.get_parent().visible = not quote.converged
	_cycle_rule.visible = not quote.converged
	_count.text = tr("singularity.progress") % [quote.count, quote.final_stage]
	_wallet.text = _amount(view.singularity.dark_matter)
	var rate := tr("singularity.rate") % _amount(str(view.singularity.rate))
	_header_gain.visible = quote.converged or quote.ok
	UiParts.fit_text(_header_gain, rate if quote.converged else tr("singularity.preview") % quote.reward, 14)
	_wallet.accessibility_name = tr("currency.dark_matter") + " " + _wallet.text
	_help.text = tr("currency.dark_matter") + " · " + view.singularity.dark_matter + "\n" + tr("singularity.help")
	_wallet.tooltip_text = _help.text
	_action.text = tr("status.converged" if quote.converged else "singularity.action")
	UiParts.fit_text(_cycle, "%d / %d" % [quote.ts, quote.required_ts], 15)
	UiParts.fit_text(_current, UiParts.compact_number(view.economy.essence), 15)
	UiParts.fit_text(_required, UiParts.compact_number(quote.threshold), 15)
	_progress.display_fraction(quote.fraction)
	var gain := tr("singularity.reward") % ("+" + str(quote.reward)) if quote.ok else tr("currency.dark_matter") + " —"
	UiParts.fit_text(_reward, gain, 15)
	UiParts.fit_text(_after, "%s · %d" % [tr("singularity.after"), quote.balance + quote.reward], 13)
	_after.visible = quote.ok
	_hint.text = tr("singularity.new_cycle" if quote.ok else "singularity.gate")
	if quote.converged:
		UiParts.fit_text(_reward, tr("currency.dark_matter") + " " + rate, 15)
		_hint.text = tr("singularity.passive")
	elif quote.is_final and quote.ok:
		_hint.text = tr("singularity.final")
	elif quote.error_code == ProgressionResult.Code.NUMERIC_LIMIT:
		_hint.text = ResetPreview.error_text(quote)
	_action.accessibility_description = _hint.text


static func _amount(value: String) -> String:
	return UiParts.wallet_number(BigNumber.parse(value).serialize())


static func comparison(quote: BreakthroughQuote, icon: Texture2D) -> Dictionary:
	var rows: Array[Array] = [
		ComparisonTable.row("layer.singularity", quote.count, quote.count + 1),
		ComparisonTable.row("currency.dark_matter", quote.balance, quote.balance + quote.reward),
		ComparisonTable.row("singularity.cycle", quote.ts, quote.ts if quote.is_final else 0),
	]
	var summary := [TranslationServer.translate("singularity.reset"), TranslationServer.translate("singularity.keep")]
	if quote.is_final:
		rows.append(ComparisonTable.row("currency.seal", quote.seals, quote.seals + quote.seal_gift))
		summary = [TranslationServer.translate("singularity.final"), TranslationServer.translate("singularity.passive")]
	var title := "feature.convergence" if quote.is_final else "singularity.action"
	return {"title": TranslationServer.translate(title), "icon": icon, "rows": rows,
		"action": "singularity.action", "ready": quote.ok, "divider_after": 2,
		"body": TranslationServer.translate("singularity.reward") % ("+" + str(quote.reward)),
		"summary": summary}
