class_name LanguageSettings
extends VBoxContainer

signal language_selected(locale: String)

var _title: Label
var _language: Label
var _options: OptionButton
var _resonance: Label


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
	var note := UiParts.row(self)
	note.add_child(UiParts.icon(preload("res://assets/ui/icons/resonance.png"), 32))
	_resonance = UiParts.wrapped("", 13, true)
	note.add_child(_resonance)


func refresh() -> void:
	_title.text = tr("nav.settings")
	_language.text = tr("settings.language")
	_options.accessibility_name = _language.text
	_options.select(1 if TranslationServer.get_locale() == "vi" else 0)
	_resonance.text = tr("resonance.planned")
