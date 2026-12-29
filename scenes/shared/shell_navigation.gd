class_name ShellNavigation
extends HBoxContainer

signal section_requested(section: String)

const SECTIONS := ["runes", "resonance", "soul_shop", "settings"]
const ICONS: Array[Texture2D] = [
	preload("res://assets/ui/icons/nav_runes_fantasy.png"),
	preload("res://assets/ui/icons/resonance.png"),
	preload("res://assets/ui/icons/soul_shop.png"),
	preload("res://assets/ui/icons/nav_settings_fantasy.png"),
]

var tabs: Array[Button] = []


func _ready() -> void:
	add_theme_constant_override(&"separation", 4)
	var group := ButtonGroup.new()
	for section: String in SECTIONS:
		var button := FooterTab.new()
		button.custom_minimum_size = Vector2(48, 48)
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(func() -> void: section_requested.emit(section))
		button.icon = ICONS[tabs.size()]
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_constant_override(&"icon_max_width", 32)
		add_child(button)
		tabs.append(button)


func refresh(section: String, rebirth_unlocked: bool) -> void:
	for index: int in SECTIONS.size():
		var destination: String = SECTIONS[index]
		var button := tabs[index] as FooterTab
		var locked := not is_available(destination, rebirth_unlocked)
		button.set_locked(locked)
		button.accessibility_name = tr("nav." + destination)
		button.accessibility_description = tr(("shop" if destination == "soul_shop" else destination) + ".locked") if locked else ""
		button.tooltip_text = button.accessibility_description if locked else button.accessibility_name
		button.set_pressed_no_signal(destination == section)


static func is_available(section: String, rebirth_unlocked: bool) -> bool:
	return section in SECTIONS and (rebirth_unlocked or section in ["runes", "settings"])
