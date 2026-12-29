class_name LanguageSettings
extends PanelContainer

signal language_selected(locale: String)
signal motion_selected(enabled: bool)

const LANGUAGES := {"en": "English", "vi": "Tiếng Việt"}

var _title: Label
var _language: Label
var _options: OptionButton
var _motion_label: Label
var _motion: CheckButton
var _motion_help: Label
var _version_label: Label
var _version: Label


func _ready() -> void:
	theme_type_variation = &"SettingsPanel"
	var content := UiParts.stack(self, 5)
	_title = UiParts.label("", 20)
	content.add_child(_title)
	content.add_child(HSeparator.new())
	var languages := UiParts.row(content)
	_language = _row_label(languages)
	_options = OptionButton.new()
	_options.theme_type_variation = &"SettingsOption"
	_options.custom_minimum_size.y = 48
	for code: String in LANGUAGES:
		_options.add_item(LANGUAGES[code])
		_options.set_item_metadata(_options.item_count - 1, code)
	_options.get_popup().add_theme_constant_override(&"v_separation", 28)
	_options.item_selected.connect(_language_chosen)
	_options.custom_minimum_size.x = 121
	languages.add_child(_options)
	content.add_child(HSeparator.new())
	var motion := UiParts.row(content)
	_motion_label = _row_label(motion)
	_motion = CheckButton.new()
	_motion.theme_type_variation = &"SettingsToggle"
	_motion.custom_minimum_size.y = 48
	_motion.toggled.connect(func(enabled: bool) -> void: motion_selected.emit(not enabled))
	_motion.custom_minimum_size.x = 79
	motion.add_child(_motion)
	_motion_help = UiParts.wrapped("", 13, true)
	content.add_child(_motion_help)
	content.add_child(HSeparator.new())
	var version_row := UiParts.row(content)
	_version_label = _row_label(version_row)
	_version = UiParts.label(str(ProjectSettings.get_setting("application/config/version")), 14)
	version_row.add_child(_version)


func refresh(reduced_motion: bool, active: bool) -> void:
	_title.text = tr("nav.settings")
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
	_motion.text = tr("settings.effects_off" if reduced_motion else "settings.effects_on")
	_motion.accessibility_name = "%s · %s" % [_motion_label.text, _motion.text]
	_motion.tooltip_text = tr("settings.reduced_motion_help")
	_motion.accessibility_description = _motion.tooltip_text
	_motion.set_pressed_no_signal(not reduced_motion)
	_motion.disabled = not active
	_motion_help.text = _motion.tooltip_text


func _row_label(row: HBoxContainer) -> Label:
	var label := UiParts.wrapped("", 14)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	return label


func _language_chosen(index: int) -> void:
	language_selected.emit(_options.get_item_metadata(index))
