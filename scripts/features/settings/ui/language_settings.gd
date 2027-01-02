class_name LanguageSettings
extends PanelContainer

signal language_selected(locale: String)
signal motion_selected(enabled: bool)
signal warning_selected(enabled: bool)
signal closed

const VALUE_WIDTH := 120
const CONTROL_HEIGHT := 44
const CHOICE_GAP := 4
const LANGUAGES := {"en": "English", "vi": "Tiếng Việt"}

var _title: Label
var _language: Label
var _options: OptionButton
var _motion_label: Label
var _motion_on: Button
var _motion_off: Button
var _motion_help: Label
var _version_label: Label
var _version: Label
var _qa_badge: Label
var _close: Button
var _warning_row: HBoxContainer
var _warning_rule: Control
var _warning_label: Label
var _warning_on: Button
var _warning_off: Button


func _ready() -> void:
	theme_type_variation = &"SettingsPanel"
	var content := UiParts.stack(self, 5)
	var outer := content
	var heading := Control.new()
	UiParts.page_frame(content).add_child(heading)
	_title = UiParts.page_heading(heading, preload("res://assets/ui/concept/settings.png"))
	var inset := MarginContainer.new()
	UiParts.page_frame(content).add_child(inset)
	# The shared page frame supplies the first four pixels of the inset.
	for edge: String in ["left", "top", "right", "bottom"]:
		inset.add_theme_constant_override("margin_" + edge, 8)
	content = UiParts.stack(inset, 0)
	var languages := _settings_row(content, preload("res://assets/ui/icons/settings_language.svg"))
	_language = _row_label(languages)
	_options = OptionButton.new()
	_options.theme_type_variation = &"SettingsOption"
	_options.custom_minimum_size = Vector2(VALUE_WIDTH, CONTROL_HEIGHT)
	_options.size_flags_vertical = SIZE_SHRINK_CENTER
	_options.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_options.add_theme_font_size_override(&"font_size", 14)
	for code: String in LANGUAGES:
		_options.add_item(LANGUAGES[code])
		_options.set_item_metadata(_options.item_count - 1, code)
	_options.get_popup().add_theme_constant_override(&"v_separation", 28)
	_options.item_selected.connect(_language_chosen)
	languages.add_child(_options)
	content.add_child(UiParts.diamond_rule())
	var motion := _settings_row(content, preload("res://assets/ui/concept/compass.png"))
	_motion_label = _row_label(motion)
	var choices := UiParts.row(motion, CHOICE_GAP)
	var group := ButtonGroup.new()
	_motion_on = _toggle_choice(choices, group, motion_selected.emit.bind(false))
	_motion_off = _toggle_choice(choices, group, motion_selected.emit.bind(true))
	_motion_help = UiParts.wrapped("", 13, true)
	_motion_help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var help_inset := MarginContainer.new()
	help_inset.add_theme_constant_override(&"margin_left", 4)
	help_inset.add_theme_constant_override(&"margin_right", 4)
	help_inset.add_theme_constant_override(&"margin_bottom", 8)
	content.add_child(help_inset)
	help_inset.add_child(_motion_help)
	content.add_child(UiParts.diamond_rule())
	_warning_row = _settings_row(content, preload("res://assets/ui/icons/mvp2/purification/phantom.png"))
	_warning_label = _row_label(_warning_row)
	var warning_choices := UiParts.row(_warning_row, CHOICE_GAP)
	var warning_group := ButtonGroup.new()
	_warning_on = _toggle_choice(warning_choices, warning_group, warning_selected.emit.bind(true))
	_warning_off = _toggle_choice(warning_choices, warning_group, warning_selected.emit.bind(false))
	_warning_rule = UiParts.diamond_rule()
	content.add_child(_warning_rule)
	_warning_row.hide()
	_warning_rule.hide()
	var version_row := _settings_row(content, preload("res://assets/ui/icons/settings_version.svg"))
	_version_label = _row_label(version_row)
	_version = UiParts.label(str(ProjectSettings.get_setting("application/config/version")), 14)
	var version_face := PanelContainer.new()
	version_face.theme_type_variation = &"SettingsVersion"
	version_face.custom_minimum_size = Vector2(VALUE_WIDTH, CONTROL_HEIGHT)
	version_face.size_flags_vertical = SIZE_SHRINK_CENTER
	version_face.mouse_filter = MOUSE_FILTER_IGNORE
	_version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_version.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	version_row.add_child(version_face)
	version_face.add_child(_version)
	_qa_badge = UiParts.label("", 13)
	_qa_badge.name = "QaBadge"
	_qa_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_qa_badge.add_theme_color_override(&"font_color", Color("#ffc75c"))
	_qa_badge.custom_minimum_size.y = 24
	_qa_badge.hide()
	content.add_child(_qa_badge)
	_close = UiParts.button("")
	_close.name = "CloseSettings"
	_close.theme_type_variation = &"CompactAction"
	_close.custom_minimum_size = Vector2(96, CONTROL_HEIGHT)
	_close.size_flags_horizontal = SIZE_SHRINK_CENTER
	_close.pressed.connect(closed.emit)
	outer.add_child(_close)


func refresh(reduced_motion: bool, active: bool, phantom_warning := true, phantom_available := false) -> void:
	_warning_row.visible = phantom_available
	_warning_rule.visible = phantom_available
	_warning_label.text = tr("phantom.warning_setting")
	_warning_on.text = tr("settings.effects_on")
	_warning_off.text = tr("settings.effects_off")
	for button: Button in [_warning_on, _warning_off]:
		button.accessibility_name = "%s · %s" % [_warning_label.text, button.text]
		button.disabled = not active
	_warning_on.set_pressed_no_signal(phantom_warning)
	_warning_off.set_pressed_no_signal(not phantom_warning)
	_title.text = tr("nav.settings")
	_close.text = tr("action.close")
	_close.accessibility_name = _close.text
	_close.disabled = not active
	_version_label.text = tr("settings.version")
	_version.accessibility_name = "%s %s" % [_version_label.text, _version.text]
	_language.text = tr("settings.language")
	_options.accessibility_name = _language.text
	var effective := PresentationPreferences.supported_locale(TranslationServer.get_locale())
	for index: int in _options.item_count:
		if _options.get_item_metadata(index) == effective:
			_options.select(index)
			break
	_motion_label.text = tr("settings.orbit_effects")
	_motion_on.text = tr("settings.effects_on")
	_motion_off.text = tr("settings.effects_off")
	_motion_help.text = tr("settings.reduced_motion_help")
	for button: Button in [_motion_on, _motion_off]:
		button.accessibility_name = "%s · %s" % [_motion_label.text, button.text]
		button.accessibility_description = _motion_help.text
		button.disabled = not active
	_motion_on.set_pressed_no_signal(not reduced_motion)
	_motion_off.set_pressed_no_signal(reduced_motion)


func _toggle_choice(row: HBoxContainer, group: ButtonGroup, selected: Callable) -> Button:
	var button := UiParts.button("")
	button.theme_type_variation = &"SettingsToggle"
	button.custom_minimum_size = Vector2((VALUE_WIDTH - CHOICE_GAP) * 0.5, CONTROL_HEIGHT)
	button.size_flags_vertical = SIZE_SHRINK_CENTER
	button.add_theme_font_size_override(&"font_size", 14)
	button.toggle_mode = true
	button.button_group = group
	button.toggled.connect(func(active: bool) -> void:
		if active:
			selected.call()
	)
	row.add_child(button)
	return button


func _settings_row(parent: VBoxContainer, texture: Texture2D) -> HBoxContainer:
	var row := UiParts.row(parent, 8)
	row.custom_minimum_size.y = 56
	var icon := UiParts.icon(texture, 32)
	icon.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(icon)
	return row


func _row_label(row: HBoxContainer) -> Label:
	var label := UiParts.wrapped("", 14)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	return label


func _language_chosen(index: int) -> void:
	language_selected.emit(_options.get_item_metadata(index))
