class_name AwakeningScreen
extends PanelContainer

signal links_requested(links: Array[String])
signal action_requested(quote: AwakeningQuote)
signal selector_requested

const ICON := preload("res://assets/ui/icons/nav_resonance.png")
const TABS := ["resonance", "formation", "refinement"]

var _tabs: Array[Button] = []
var _pages: Array[Control] = []
var _title: Label
var _selected := 0
var _resonance: ResonanceScreen
var _formation: FormationScreen
var _refinement: RefinementScreen


func configure(game: GameManagerNode, catalog: Dictionary, runes: Array[Dictionary]) -> void:
	_resonance = ResonanceScreen.new()
	_resonance.configure(catalog, runes)
	_resonance.links_requested.connect(links_requested.emit)
	_formation = FormationScreen.new()
	_formation.configure(game, catalog.awakening, runes)
	_formation.action_requested.connect(action_requested.emit)
	_formation.selector_requested.connect(selector_requested.emit)
	_refinement = RefinementScreen.new()
	_refinement.configure(game, catalog.awakening, runes)
	_refinement.action_requested.connect(action_requested.emit)
	_pages.assign([_resonance, _formation, _refinement])


func _ready() -> void:
	theme_type_variation = &"ProgressionPanel"
	size_flags_vertical = SIZE_EXPAND_FILL
	var body := UiParts.stack(self, 4)
	var heading := Control.new()
	UiParts.page_frame(body).add_child(heading)
	_title = UiParts.page_heading(heading, ICON)
	var tabs := UiParts.row(body, 3)
	for index: int in TABS.size():
		var button := UiParts.button("")
		button.custom_minimum_size.y = 44
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.theme_type_variation = &"OrbitEffectChip"
		button.toggle_mode = true
		button.pressed.connect(_select.bind(index))
		tabs.add_child(button)
		_tabs.append(button)
	var content := UiParts.page_frame(body, true)
	for page: Control in _pages:
		content.add_child(page)
	_select(0)


func refresh(view: Dictionary) -> void:
	_title.text = tr("layer.awakening")
	for index: int in TABS.size():
		_tabs[index].text = tr("feature." + TABS[index])
	_resonance.refresh(view)
	_formation.refresh(view)
	_refinement.refresh(view)


func _select(index: int) -> void:
	if _selected != index:
		_formation.clear_slot_selection()
	_selected = index
	for page: int in _pages.size():
		_pages[page].visible = page == index
		_tabs[page].theme_type_variation = &"ShopPrice" if page == index else &"OrbitEffectChip"
		_tabs[page].set_pressed_no_signal(page == index)
