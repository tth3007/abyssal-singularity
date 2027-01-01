class_name SingularityScreen
extends PanelContainer

signal requested
signal purification_requested(quote: PurificationQuote)

const TAB_ART: Array[Texture2D] = [
	preload("res://assets/ui/icons/mvp2/singularity.png"),
	preload("res://assets/ui/icons/mvp2/purification/array.png"),
	preload("res://assets/ui/icons/mvp2/purification/purification.png"),
	preload("res://assets/ui/icons/mvp2/purification/phantom.png"),
]

var _tabs := ProgressionTabs.new()
var _array := SingularityArray.new()
var _purification := PurificationScreen.new()
var _game: GameManagerNode
var _heading: Label
var _echo: TextureRect
var _eclipse: Label
var _unlock_frame: PanelContainer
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
	var heading := Control.new()
	UiParts.page_frame(outer).add_child(heading)
	_heading = UiParts.page_heading(heading, get_theme_icon(&"core", &"Singularity"))
	outer.add_child(_tabs)
	var body := VBoxContainer.new()
	body.mouse_filter = MOUSE_FILTER_PASS
	body.add_theme_constant_override(&"separation", 4)
	_tabs.build(["singularity.action", "nav.singularity_tree", "nav.purification", "nav.phantom"],
		[body, _array, _purification, Control.new()], [0, 0, 1, 0], TAB_ART, [3],
		"purification.unlock")
	_purification.purchase_requested.connect(purification_requested.emit)
	_build_core(body)
	_build_gates(body)
	_build_reward(body)
	_action = UiParts.button("")
	_action.theme_type_variation = &"RuneDetailAction"
	_action.add_theme_font_size_override(&"font_size", 18)
	_action.pressed.connect(requested.emit)
	body.add_child(_action)
	var note := OrnamentalTextSeparator.new()
	note.font_size = 13
	body.add_child(note)
	_hint = note.label
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.size_flags_horizontal = SIZE_EXPAND_FILL
	_hint.size_flags_stretch_ratio = 6.0
	_eclipse = UiParts.wrapped("", 15)
	_eclipse.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_eclipse.modulate = Color("#ffd273")
	_unlock_frame = UiParts.page_frame(body)
	UiParts.compact_inset(_unlock_frame, Vector2(10, 8)).add_child(_eclipse)


func _build_core(body: VBoxContainer) -> void:
	var hero := Control.new()
	hero.custom_minimum_size.y = 104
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
	var box := UiParts.stack(UiParts.compact_inset(UiParts.page_frame(body), Vector2(10, 8)), 4)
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
	var name_label := UiParts.wrapped(key, 14)
	name_label.size_flags_stretch_ratio = 1.55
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
	var row := UiParts.row(UiParts.compact_inset(UiParts.page_frame(body), Vector2(10, 8)), 8)
	row.custom_minimum_size.y = 56
	row.add_child(UiParts.icon(get_theme_icon(&"matter", &"Singularity"), 44))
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
	_tabs.refresh(quote.count, view.reduced_motion)
	if view.purification.unlocked:
		_purification.refresh(view.purification, _game, view.active)
	_array.refresh(view.singularity.milestones, quote)
	_heading.text = tr("layer.singularity")
	_title.text = tr("feature.convergence" if quote.converged else "singularity.action")
	_echo.visible = quote.converged
	_unlock_frame.visible = view.access.eclipse
	_eclipse.text = tr("singularity.eclipse") % view.singularity.secret_seals
	_cycle.get_parent().visible = not quote.converged
	_cycle_rule.visible = not quote.converged
	_count.text = tr("singularity.progress") % [quote.count, quote.final_stage]
	var rate := tr("singularity.rate") % _amount(str(view.singularity.rate))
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
