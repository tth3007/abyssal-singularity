class_name ProgressionTabs
extends VBoxContainer

signal selection_changed(index: int)

const TAB_HEIGHT := 44

var buttons: Array[Button] = []
var selected := 0

var _captions: Array[Label] = []
var _seals: Array[SealOverlay] = []
var _pages: Array[Control] = []
var _keys: PackedStringArray
var _gates: PackedInt32Array
var _cycle := 0
var _permanently_locked := PackedInt32Array()
var _gate_label := "awakening.unlock_cycle"
var _artwork: Array[Texture2D] = []


func build(keys: PackedStringArray, pages: Array[Control], gates: PackedInt32Array, artwork: Array[Texture2D] = [],
		permanently_locked := PackedInt32Array(), gate_label := "awakening.unlock_cycle") -> void:
	_keys = keys
	_pages = pages
	_gates = gates
	_artwork = artwork
	_permanently_locked = permanently_locked
	_gate_label = gate_label
	size_flags_vertical = SIZE_EXPAND_FILL
	add_theme_constant_override(&"separation", 4)
	var row := UiParts.row(self, 3)
	for index: int in keys.size():
		_add_button(row, index)
	var inset := UiParts.compact_inset(UiParts.page_frame(self, true))
	for page: Control in pages:
		inset.add_child(page)
	_select(0)


func _add_button(row: HBoxContainer, index: int) -> void:
	var button := UiParts.button("")
	button.custom_minimum_size = Vector2(48, TAB_HEIGHT if _artwork.is_empty() else 65)
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.toggle_mode = true
	button.clip_contents = true
	button.pressed.connect(_select.bind(index))
	row.add_child(button)
	button.add_theme_stylebox_override(&"disabled", button.get_theme_stylebox(&"disabled", &"ShopPrice"))
	var content := UiParts.stack(button, 1)
	content.mouse_filter = MOUSE_FILTER_IGNORE
	content.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	content.offset_left = 4
	content.offset_right = -4
	content.offset_top = 8 if not _artwork.is_empty() else 4
	content.offset_bottom = -8 if not _artwork.is_empty() else -4
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	if not _artwork.is_empty():
		var emblem := UiParts.icon(_artwork[index], 31)
		emblem.size_flags_horizontal = SIZE_SHRINK_CENTER
		content.add_child(emblem)
	var title_row := UiParts.row(content, 2)
	title_row.mouse_filter = MOUSE_FILTER_IGNORE
	if not _artwork.is_empty():
		title_row.add_child(_caption_line())
	var caption := UiParts.label("", 14)
	caption.mouse_filter = MOUSE_FILTER_IGNORE
	caption.clip_text = true
	caption.size_flags_horizontal = SIZE_EXPAND_FILL
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var font_size := 14 if _artwork.is_empty() else 12
	caption.resized.connect(func() -> void: UiParts.fit_text(caption, caption.text, font_size))
	title_row.add_child(caption)
	if not _artwork.is_empty():
		title_row.add_child(_caption_line())
	buttons.append(button)
	_captions.append(caption)
	var seal := SealOverlay.new()
	seal.visible = is_locked(index)
	button.add_child(seal)
	seal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	seal.offset_top = 5 if not _artwork.is_empty() else 9
	seal.offset_bottom = -21 if not _artwork.is_empty() else -9
	_seals.append(seal)


func _caption_line() -> Control:
	var line := ColorRect.new()
	line.color = Color("#9475aa")
	line.custom_minimum_size = Vector2(5, 1)
	line.size_flags_vertical = SIZE_SHRINK_CENTER
	line.mouse_filter = MOUSE_FILTER_IGNORE
	return line


func refresh(cycle: int, reduced_motion: bool) -> void:
	_cycle = cycle
	for index: int in buttons.size():
		var title := tr(_keys[index])
		var button := buttons[index]
		var locked := is_locked(index)
		button.accessibility_name = title
		button.accessibility_description = _requirement_text(index) if locked else ""
		button.tooltip_text = button.accessibility_description
		UiParts.fit_text(_captions[index], title, 14 if _artwork.is_empty() else 12)
		button.disabled = locked
		_seals[index].display(SealOverlay.State.SEALED if locked else SealOverlay.State.OPEN, reduced_motion)
		_captions[index].theme_type_variation = &"MutedLabel" if locked else &""
	if is_locked(selected):
		_select(0)
	_show_page()


func is_locked(index: int) -> bool:
	return index in _permanently_locked or _cycle < _gates[index]


func _requirement_text(index: int) -> String:
	if index in _permanently_locked:
		return tr("status.unavailable")
	return tr("awakening.unlock_requirement") + "\n" + tr(_gate_label) % _gates[index]


func _select(index: int) -> void:
	if is_locked(index):
		return
	var changed := selected != index
	selected = index
	for page: int in buttons.size():
		buttons[page].theme_type_variation = &"ShopPrice" if page == index else &"OrbitEffectChip"
		if not _artwork.is_empty():
			_apply_icon_tab_frame(buttons[page])
		buttons[page].set_pressed_no_signal(page == index)
	_show_page()
	if changed:
		selection_changed.emit(index)


func _show_page() -> void:
	var locked := is_locked(selected)
	for index: int in _pages.size():
		_pages[index].visible = index == selected and not locked


func _apply_icon_tab_frame(button: Button) -> void:
	var variation := button.theme_type_variation
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]:
		var origin := get_theme_stylebox(&"disabled", &"ShopPrice") if state == &"disabled" \
			else get_theme_stylebox(&"normal" if state == &"hover_pressed" else state, variation)
		var frame := origin.duplicate() as StyleBoxTexture
		if frame == null:
			continue
		frame.expand_margin_top = -2
		frame.expand_margin_bottom = -2
		button.add_theme_stylebox_override(state, frame)
