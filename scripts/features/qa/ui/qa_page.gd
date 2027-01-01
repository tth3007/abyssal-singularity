extends PanelContainer

const SESSION := preload("res://scripts/core/qa/qa_session.gd")
const RUNES := preload("res://scripts/features/qa/ui/qa_runes.gd")
const ICON := preload("res://assets/ui/qa/gm_tool_crystal.png")
const SCENARIO_KEYS := ["feature.resonance", "feature.formation", "feature.refinement",
	"gm.boundary", "layer.transcendence", "gm.ten", "feature.convergence", "gm.dark_hall", "gm.dark_hall_converged", "gm.phantom_ready", "gm.phantom_all"]
const SCENARIO_ICONS := [preload("res://assets/ui/icons/nav_resonance.png"), FormationScreen.FORMATION_ICON,
	preload("res://assets/ui/icons/stat_speed.png"), ResetPreview.REBIRTH_ICON,
	TalentTree.ENTRY_ICON, preload("res://assets/ui/concept/compass.png"),
	preload("res://assets/ui/icons/mvp2/singularity.png"), preload("res://assets/ui/icons/nav_soul_hall.png"),
	preload("res://assets/ui/icons/mvp2/dark_matter.png"), preload("res://assets/ui/icons/mvp2/purification/phantom.png"),
	preload("res://assets/ui/icons/mvp2/purification/energy.png")]
const RESOURCES := ["essence", "soul_shards", "cycle"]
const RESOURCE_KEYS := ["currency.essence", "currency.soul_shards", "layer.rebirth"]
const RESOURCE_ICONS := [preload("res://assets/ui/concept/essence.png"),
	preload("res://assets/ui/concept/soul_stones.png"), ResetPreview.REBIRTH_ICON]

var tabs := ProgressionTabs.new()
var fields: Array[LineEdit] = []
var runes := RUNES.new()
var badge: Label
var _rows: Array[Label] = []
var _message: Label
var _actions: HBoxContainer
var _confirmation: HBoxContainer
var _request: Callable
var _scrolls: Array[Control] = []


func build(entries: Array[Dictionary], request: Callable, leave: Callable) -> void:
	_request = request
	theme_type_variation = &"ProgressionPanel"
	size_flags_vertical = SIZE_EXPAND_FILL
	var body := UiParts.stack(self, 4)
	var heading := Control.new()
	UiParts.page_frame(body).add_child(heading)
	UiParts.page_heading(heading, ICON).text = "GM"
	badge = UiParts.label("", 13)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.add_theme_color_override(&"font_color", Color("#ffc75c"))
	body.add_child(badge)
	body.add_child(tabs)
	var scenarios := _list()
	var resources := _list()
	var controls := _list()
	tabs.build(["gm.scenarios", "gm.resources", "gm.time"], _scrolls, [0, 0, 0])
	tabs.selection_changed.connect(func(_index: int) -> void:
		_message.text = ""
		_message.hide()
		cancel_reset())
	_build_scenarios(scenarios)
	_build_resources(resources)
	controls.add_child(runes)
	runes.build(entries, request)
	_message = UiParts.wrapped("", 13)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(_message)
	_actions = UiParts.row(body)
	_action(_actions, "gm.reset", _ask_reset, "Reset", true)
	_action(_actions, "gm.return", leave, "Return")
	_confirmation = UiParts.row(body)
	_action(_confirmation, "action.cancel", cancel_reset, "Cancel")
	_action(_confirmation, "action.confirm", _reset, "Confirm", true)
	_confirmation.hide()


func _list() -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.scroll_deadzone = 8
	_scrolls.append(scroll)
	var list := UiParts.stack(scroll, 0)
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	return list


func _build_scenarios(list: VBoxContainer) -> void:
	var ids := SESSION.FIXTURES.SCENARIOS.keys()
	for index: int in ids.size():
		var id: String = ids[index]
		var cycle: int = SESSION.FIXTURES.SCENARIOS[id]
		var row := _row(list, SCENARIO_ICONS[index], SCENARIO_KEYS[index], cycle)
		_action(row, "gm.enter", _request.bind("scenario", id), id)


func _build_resources(list: VBoxContainer) -> void:
	for index: int in RESOURCES.size():
		var row := _row(list, RESOURCE_ICONS[index], RESOURCE_KEYS[index])
		var field := RUNES.input_box(row, RESOURCE_KEYS[index], "")
		fields.append(field)
		_action(row, "gm.set", _set_resource.bind(index), RESOURCES[index])
	list.add_child(UiParts.diamond_rule())
	_action(list, "gm.unlock", _request.bind("unlock"), "Unlock")


func _set_resource(index: int) -> void:
	_request.call(RESOURCES[index], fields[index].text.strip_edges())


func _row(list: VBoxContainer, texture: Texture2D, key: String, ts := 0) -> HBoxContainer:
	if list.get_child_count() > 0:
		list.add_child(UiParts.diamond_rule())
	var row := UiParts.row(list, 4)
	row.custom_minimum_size.y = 56
	row.add_child(UiParts.icon(texture, 26))
	var caption := UiParts.wrapped("", 14)
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Rebuild the localized template when returning from Settings.
	caption.set_meta("label_key", key)
	caption.set_meta("cycle", ts)
	_rows.append(caption)
	row.add_child(caption)
	return row


func _action(parent: Container, key: String, action: Callable, tag: String, danger := false) -> void:
	var button := RUNES.action(parent, key, action, tag)
	button.size_flags_horizontal = SIZE_EXPAND_FILL if parent in [_actions, _confirmation] else SIZE_SHRINK_CENTER
	button.custom_minimum_size.x = 60
	if danger:
		button.modulate = Color("#ff848c")


func open(view: Dictionary, speed: int) -> void:
	cancel_reset()
	tabs.refresh(0, true)
	for caption: Label in _rows:
		var label := tr(caption.get_meta("label_key"))
		var ts: int = caption.get_meta("cycle")
		caption.text = tr("gm.milestone") % [ts, label] if ts > 0 else label
	for scroll: ScrollContainer in _scrolls:
		scroll.scroll_vertical = 0
	_message.hide()
	for index: int in fields.size():
		fields[index].accessibility_name = tr(RESOURCE_KEYS[index])
		fields[index].clear()
	sync(view, speed)


func sync(view: Dictionary, speed: int) -> void:
	runes.refresh(view, speed)


func feedback(error: String) -> void:
	_message.text = tr(error if not error.is_empty() else "gm.done")
	_message.add_theme_color_override(&"font_color", Color("#ff8888") if not error.is_empty() else Color("#99eec4"))
	_message.show()


func _ask_reset() -> void:
	_actions.hide()
	_confirmation.show()
	tabs.hide()
	feedback("gm.confirm")


func cancel_reset() -> bool:
	if not _confirmation.visible:
		return false
	_confirmation.hide()
	_actions.show()
	tabs.show()
	_message.hide()
	return true


func _reset() -> void:
	if cancel_reset():
		_request.call("reset", "confirmed")
