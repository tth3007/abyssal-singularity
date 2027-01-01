class_name ShellNavigation
extends HBoxContainer

signal section_requested(section: String)

const SECTIONS := ["runes", "rebirth", "singularity", "devour", "eternity"]
const ICONS: Array[Texture2D] = [
	preload("res://assets/ui/concept/compass.png"),
	preload("res://assets/ui/icons/rebirth.png"),
	null,
	preload("res://assets/ui/icons/nav_devour.png"),
	preload("res://assets/ui/icons/nav_eternity.png"),
]

var tabs: Array[Button] = []
var _access := {}


func _ready() -> void:
	add_theme_constant_override(&"separation", 1)
	var group := ButtonGroup.new()
	for section: String in SECTIONS:
		var button := FooterTab.new()
		button.custom_minimum_size = Vector2(48, 52)
		button.theme_type_variation = &"VaultTab"
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(func() -> void: section_requested.emit(section))
		button.artwork = get_theme_icon(&"core", &"Singularity") if section == "singularity" else ICONS[tabs.size()]
		button.show_separator = not tabs.is_empty()
		button.rail_edge = -1 if tabs.is_empty() else (1 if tabs.size() == SECTIONS.size() - 1 else 0)
		add_child(button)
		tabs.append(button)


func update_access(view: Dictionary) -> bool:
	var access: Dictionary = view.access
	if access == _access:
		return false
	_access = access
	return true


func refresh(section: String, reduced_motion := false) -> void:
	for index: int in SECTIONS.size():
		var destination: String = SECTIONS[index]
		var button := tabs[index] as FooterTab
		var locked := not is_available(destination)
		button.set_locked(locked, reduced_motion)
		button.accessibility_name = tr("nav." + destination)
		button.accessibility_description = tr(("awakening" if destination == "rebirth" else destination) + ".locked") if locked else ""
		if locked and destination == "devour" and _access.get("eclipse", false):
			button.accessibility_description = tr("devour.qualified")
		if locked:
			button.accessibility_description = tr("status.sealed") + " · " + button.accessibility_description
		button.tooltip_text = button.accessibility_description if locked else button.accessibility_name
		button.set_selected(destination == section or (destination == "rebirth" and section in ["soul_shop", "awakening"]))


func set_readiness(rebirth: bool, breakthrough: bool) -> void:
	(tabs[1] as FooterTab).set_readiness(rebirth)
	(tabs[2] as FooterTab).set_readiness(breakthrough)


func set_compact(compact: bool) -> void:
	for button: Button in tabs:
		(button as FooterTab).set_compact(compact)


func _draw() -> void:
	draw_style_box(get_theme_stylebox(&"panel", &"NavigationRail"), Rect2(Vector2.ZERO, size))


func is_available(section: String) -> bool:
	if section == "rebirth":
		return _access.get("soul_shop", false)
	return section in ["runes", "settings"] or _access.get(section, false)
