class_name LanguageSettings
extends VBoxContainer

signal language_selected(locale: String)
signal motion_selected(enabled: bool)

var _title: Label
var _language: Label
var _options: OptionButton
var _motion: CheckButton


func _ready() -> void:
	_title = UiParts.label("", 20)
	add_child(_title)
	_language = UiParts.label("")
	add_child(_language)
	_options = OptionButton.new()
	_options.custom_minimum_size.y = 48
	_options.add_item("English")
	_options.add_item("Tiếng Việt")
	_options.get_popup().add_theme_constant_override(&"v_separation", 28)
	_options.item_selected.connect(
		func(index: int) -> void: language_selected.emit("vi" if index == 1 else "en")
	)
	add_child(_options)
	_motion = CheckButton.new()
	_motion.custom_minimum_size.y = 48
	_motion.toggled.connect(func(enabled: bool) -> void: motion_selected.emit(enabled))
	add_child(_motion)


func refresh(reduced_motion: bool, active: bool) -> void:
	_title.text = tr("nav.settings")
	_language.text = tr("settings.language")
	_options.accessibility_name = _language.text
	_options.select(1 if TranslationServer.get_locale() == "vi" else 0)
	_motion.text = tr("settings.reduced_motion")
	_motion.accessibility_name = _motion.text
	_motion.tooltip_text = tr("settings.reduced_motion_help")
	_motion.accessibility_description = _motion.tooltip_text
	_motion.set_pressed_no_signal(reduced_motion)
	_motion.disabled = not active
