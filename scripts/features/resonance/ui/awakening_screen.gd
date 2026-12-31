class_name AwakeningScreen
extends PanelContainer

signal links_requested(links: Array[String])
signal action_requested(quote: AwakeningQuote)
signal selector_requested

const ICON := preload("res://assets/ui/icons/nav_awakening.png")
const TABS := ["feature.resonance", "feature.formation", "feature.refinement"]

var _tabs: Array[Button] = []
var _pages: Array[Control] = []
var _title: Label
var _subtabs: ProgressionTabs
var _gates: PackedInt32Array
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
	_gates = [0, catalog.awakening.forms.tu_linh.ts, catalog.awakening.rank_ts]


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	theme_type_variation = &"ProgressionPanel"
	size_flags_vertical = SIZE_EXPAND_FILL
	var body := UiParts.stack(self, 4)
	var heading := Control.new()
	UiParts.page_frame(body).add_child(heading)
	_title = UiParts.page_heading(heading, ICON)
	_subtabs = ProgressionTabs.new()
	body.add_child(_subtabs)
	_subtabs.build(TABS, _pages, _gates)
	_tabs = _subtabs.buttons
	_subtabs.selection_changed.connect(func(_index: int) -> void: _formation.clear_slot_selection())


func refresh(view: Dictionary) -> void:
	_title.text = tr("layer.awakening")
	_subtabs.refresh(view.awakening.ts, view.reduced_motion)
	_resonance.refresh(view)
	if _subtabs.is_locked(1):
		_formation.clear_slot_selection()
	else:
		_formation.refresh(view)
	if not _subtabs.is_locked(2):
		_refinement.refresh(view)
