class_name ProgressionTabs
extends VBoxContainer

signal selection_changed(index: int)

const TAB_HEIGHT := 44

var buttons: Array[Button] = []
var seals: Array[SealOverlay] = []
var requirement: Label
var selected := 0

var _captions: Array[Label] = []
var _pages: Array[Control] = []
var _keys: PackedStringArray
var _gates: PackedInt32Array
var _cycle := 0


func build(keys: PackedStringArray, pages: Array[Control], gates: PackedInt32Array) -> void:
	_keys = keys
	_pages = pages
	_gates = gates
	size_flags_vertical = SIZE_EXPAND_FILL
	add_theme_constant_override(&"separation", 4)
	var row := UiParts.row(self, 3)
	for index: int in keys.size():
		_add_button(row, index)
	var inset := UiParts.compact_inset(UiParts.page_frame(self, true))
	for page: Control in pages:
		inset.add_child(page)
	requirement = UiParts.wrapped("", 15)
	requirement.name = "SubtabRequirement"
	requirement.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	requirement.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	requirement.add_theme_color_override(&"font_color", get_theme_color(&"danger", &"ShellTokens"))
	inset.add_child(requirement)
	_select(0)


func _add_button(row: HBoxContainer, index: int) -> void:
	var button := UiParts.button("")
	button.custom_minimum_size = Vector2(48, TAB_HEIGHT)
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.toggle_mode = true
	button.pressed.connect(_select.bind(index))
	row.add_child(button)
	var content := UiParts.row(button, 2)
	content.mouse_filter = MOUSE_FILTER_IGNORE
	content.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	content.offset_left = 6
	content.offset_right = -6
	var seal := SealOverlay.new()
	seal.custom_minimum_size = Vector2(19, 19)
	seal.size_flags_vertical = SIZE_SHRINK_CENTER
	content.add_child(seal)
	var caption := UiParts.label("", 14)
	caption.mouse_filter = MOUSE_FILTER_IGNORE
	caption.clip_text = true
	caption.size_flags_horizontal = SIZE_EXPAND_FILL
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.resized.connect(func() -> void: UiParts.fit_text(caption, caption.text, 14))
	content.add_child(caption)
	buttons.append(button)
	seals.append(seal)
	_captions.append(caption)


func refresh(cycle: int, reduced_motion: bool) -> void:
	_cycle = cycle
	for index: int in buttons.size():
		var title := tr(_keys[index])
		var button := buttons[index]
		var locked := is_locked(index)
		button.accessibility_name = title
		button.accessibility_description = _requirement_text(index) if locked else ""
		button.tooltip_text = button.accessibility_description
		UiParts.fit_text(_captions[index], title, 14)
		# Sealed tabs remain navigable. The X-chain has its own space beside the caption.
		seals[index].visible = locked
		seals[index].display(SealOverlay.State.SEALED if locked else SealOverlay.State.OPEN, reduced_motion)
	_show_page()


func is_locked(index: int) -> bool:
	return _cycle < _gates[index]


func _requirement_text(index: int) -> String:
	return tr("awakening.unlock_requirement") + "\n" + tr("awakening.unlock_cycle") % _gates[index]


func _select(index: int) -> void:
	var changed := selected != index
	selected = index
	for page: int in buttons.size():
		buttons[page].theme_type_variation = &"ShopPrice" if page == index else &"OrbitEffectChip"
		buttons[page].set_pressed_no_signal(page == index)
	_show_page()
	if changed:
		selection_changed.emit(index)


func _show_page() -> void:
	var locked := is_locked(selected)
	for index: int in _pages.size():
		_pages[index].visible = index == selected and not locked
	requirement.visible = locked
	requirement.text = _requirement_text(selected) if locked else ""
