class_name ShellNavigation
extends HBoxContainer

signal section_requested(section: String)

const SECTIONS := ["runes", "awakening", "soul_shop", "settings"]
const ICONS: Array[Texture2D] = [
	preload("res://assets/ui/concept/compass.png"),
	preload("res://assets/ui/icons/nav_resonance.png"),
	preload("res://assets/ui/icons/nav_soul_hall.png"),
	preload("res://assets/ui/concept/settings.png"),
]

var tabs: Array[Button] = []


func _ready() -> void:
	add_theme_constant_override(&"separation", 1)
	var group := ButtonGroup.new()
	for section: String in SECTIONS:
		var button := FooterTab.new()
		button.custom_minimum_size = Vector2(48, 61)
		button.theme_type_variation = &"VaultTab"
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(func() -> void: section_requested.emit(section))
		button.artwork = ICONS[tabs.size()]
		button.show_separator = not tabs.is_empty()
		button.rail_edge = -1 if tabs.is_empty() else (1 if tabs.size() == SECTIONS.size() - 1 else 0)
		button.wide_art = section == "awakening"
		add_child(button)
		tabs.append(button)


func refresh(section: String, rebirth_unlocked: bool, awakening_unlocked: bool, reduced_motion := false) -> void:
	for index: int in SECTIONS.size():
		var destination: String = SECTIONS[index]
		var button := tabs[index] as FooterTab
		var locked := not is_available(destination, rebirth_unlocked, awakening_unlocked)
		button.set_locked(locked, reduced_motion)
		button.accessibility_name = tr("nav." + destination)
		button.accessibility_description = tr(("shop" if destination == "soul_shop" else destination) + ".locked") if locked else ""
		if locked:
			button.accessibility_description = tr("status.sealed") + " · " + button.accessibility_description
		button.tooltip_text = button.accessibility_description if locked else button.accessibility_name
		button.set_selected(destination == section)


func set_compact(compact: bool) -> void:
	for button: Button in tabs:
		(button as FooterTab).set_compact(compact)


func _draw() -> void:
	draw_style_box(get_theme_stylebox(&"panel", &"NavigationRail"), Rect2(Vector2.ZERO, size))


static func is_available(section: String, rebirth_unlocked: bool, awakening_unlocked: bool) -> bool:
	match section:
		"awakening":
			return awakening_unlocked
		"soul_shop":
			return rebirth_unlocked
		_:
			return section in ["runes", "settings"]
