class_name LanguageSettings
extends PanelContainer

signal language_selected(locale: String)
signal motion_selected(enabled: bool)

const LANGUAGES := {"en": "English", "vi": "Tiếng Việt"}

var _title: Label
var _language: Label
var _options: OptionButton
var _motion: CheckButton
var _motion_help: Label


func _ready() -> void:
	theme_type_variation = &"SettingsPanel"
	var content := UiParts.stack(self, 10)
	_title = UiParts.label("", 20)
	content.add_child(_title)
	_language = UiParts.label("")
	content.add_child(_language)
	_options = OptionButton.new()
	_options.theme_type_variation = &"SettingsOption"
	_options.custom_minimum_size.y = 48
	for code: String in LANGUAGES:
		_options.add_item(LANGUAGES[code])
		_options.set_item_metadata(_options.item_count - 1, code)
	_options.get_popup().add_theme_constant_override(&"v_separation", 28)
	_options.item_selected.connect(_language_chosen)
	content.add_child(_options)
	_motion = CheckButton.new()
	_motion.theme_type_variation = &"SettingsToggle"
	_motion.custom_minimum_size.y = 48
	_motion.toggled.connect(func(enabled: bool) -> void: motion_selected.emit(enabled))
	content.add_child(_motion)
	_motion_help = UiParts.wrapped("", 13, true)
	content.add_child(_motion_help)


func refresh(reduced_motion: bool, active: bool) -> void:
	_title.text = tr("nav.settings")
	_language.text = tr("settings.language")
	_options.accessibility_name = _language.text
	var effective := PresentationPreferences.supported_locale(TranslationServer.get_locale())
	for index: int in _options.item_count:
		if _options.get_item_metadata(index) == effective:
			_options.select(index)
			break
	_motion.text = tr("settings.reduced_motion")
	_motion.accessibility_name = _motion.text
	_motion.tooltip_text = tr("settings.reduced_motion_help")
	_motion.accessibility_description = _motion.tooltip_text
	_motion.set_pressed_no_signal(reduced_motion)
	_motion.disabled = not active
	_motion_help.text = _motion.tooltip_text


func _language_chosen(index: int) -> void:
	language_selected.emit(_options.get_item_metadata(index))
