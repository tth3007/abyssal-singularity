class_name SingularityScreen
extends PanelContainer

signal requested
signal milestones_requested
signal matter_purchase_requested(quote: MatterPurchaseQuote)
signal phantom_purchase_requested(quote: PhantomQuote)

const TAB_ART: Array[Texture2D] = [
	preload("res://assets/ui/icons/mvp2/purification/array.png"),
	preload("res://assets/ui/icons/mvp2/purification/purification.png"),
	preload("res://assets/ui/icons/nav_soul_hall.png"),
	preload("res://assets/ui/icons/mvp2/purification/phantom.png"),
]

var _tabs := ProgressionTabs.new()
var _milestones_button: Button
var _purification := PurificationScreen.new()
var _dark_hall := DarkHallScreen.new()
var _phantoms := PhantomScreen.new()
var _game: GameManagerNode
var _heading: Label
var _title_frame: PanelContainer
var _eclipse: Label
var _unlock_frame: PanelContainer
var _panel := BreakthroughPanel.new()
var _action: Button
var _hint: Label


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	theme_type_variation = &"ProgressionPanel"
	size_flags_vertical = SIZE_EXPAND_FILL
	var outer := UiParts.stack(self, 4)
	var heading := Control.new()
	_title_frame = UiParts.page_frame(outer)
	_title_frame.add_child(heading)
	_heading = UiParts.page_heading(heading, get_theme_icon(&"core", &"Singularity"))
	outer.add_child(_tabs)
	var body := VBoxContainer.new()
	body.mouse_filter = MOUSE_FILTER_PASS
	body.add_theme_constant_override(&"separation", 4)
	_phantoms.game = _game
	_tabs.build(["singularity.action", "nav.purification", "nav.dark_hall", "nav.phantom"],
		[body, _purification, _dark_hall, _phantoms], [0, 1, int(_game.ui_catalog().dark_hall_gate), int(_game.ui_catalog().phantom_gate)], TAB_ART, [],
		"purification.unlock")
	_purification.purchase_requested.connect(matter_purchase_requested.emit)
	_dark_hall.purchase_requested.connect(matter_purchase_requested.emit)
	_phantoms.purchase_requested.connect(phantom_purchase_requested.emit)
	_panel.page_mode = true
	body.add_child(_panel)
	var actions := UiParts.row(body, 6)
	_action = _compact_action(actions, "")
	_action.pressed.connect(requested.emit)
	_milestones_button = _compact_action(actions, "singularity.milestones_button")
	_milestones_button.pressed.connect(milestones_requested.emit)
	var note := OrnamentalTextSeparator.new()
	note.font_size = 13
	body.add_child(note)
	_hint = note.label
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.size_flags_horizontal = SIZE_EXPAND_FILL
	_hint.size_flags_stretch_ratio = 6.0
	_eclipse = UiParts.wrapped("", 15)
	_eclipse.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_eclipse.modulate = Color("#ffd273")
	_unlock_frame = UiParts.page_frame(body)
	UiParts.compact_inset(_unlock_frame, Vector2(10, 8)).add_child(_eclipse)


func _compact_action(parent: HBoxContainer, key: String) -> Button:
	var button := UiParts.button(key)
	button.theme_type_variation = &"CompactAction"
	button.custom_minimum_size.y = 44
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.clip_text = true
	button.add_theme_font_size_override(&"font_size", 14)
	parent.add_child(button)
	return button


func refresh(view: Dictionary, quote: BreakthroughQuote) -> void:
	_action.disabled = not view.active or not quote.ok
	if quote.threshold.is_empty():
		_hint.text = tr("status.unavailable")
		_hint.get_parent().visible = true
		return
	_tabs.refresh(quote.count, view.reduced_motion)
	if view.purification.unlocked:
		_purification.refresh(view.purification, _game, view.active)
	if view.dark_hall.unlocked:
		_dark_hall.refresh(view.dark_hall, _game, view.active)
	if _game.phantoms.available():
		_phantoms.refresh(view.active)
	_milestones_button.disabled = not view.active
	_milestones_button.text = tr("singularity.milestones_button")
	_heading.text = tr("layer.singularity")
	_panel.refresh(quote, view, false)
	_unlock_frame.visible = view.access.eclipse
	_eclipse.text = tr("singularity.eclipse") % _amount(str(view.singularity.secret_seals))
	_action.text = tr("status.converged" if quote.converged else "singularity.action")
	_hint.text = ""
	if quote.error_code == ProgressionResult.Code.NUMERIC_LIMIT:
		_hint.text = ResetPreview.error_text(quote)
	_hint.get_parent().visible = not _hint.text.is_empty()
	_action.accessibility_description = _hint.text if not _hint.text.is_empty() else tr("singularity.passive" if quote.converged else ("singularity.new_cycle" if quote.ok else "singularity.gate"))


static func _amount(value: String) -> String:
	return UiParts.wallet_number(BigNumber.parse(value).serialize())


func set_short(short: bool) -> void:
	_title_frame.visible = not short
	_tabs.set_short(short, tr("layer.singularity"), get_theme_icon(&"core", &"Singularity"))
