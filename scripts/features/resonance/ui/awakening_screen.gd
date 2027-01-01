class_name AwakeningScreen
extends PanelContainer

signal links_requested(links: Array[String])
signal action_requested(quote: AwakeningQuote)
signal selector_requested

const ICON := preload("res://assets/ui/icons/rebirth.png")
const TABS := ["nav.soul_shop", "feature.resonance", "feature.formation", "feature.refinement"]
const ARTWORK: Array[Texture2D] = [preload("res://assets/ui/icons/nav_soul_hall.png"),
	preload("res://assets/ui/icons/nav_resonance.png"), preload("res://assets/ui/icons/formation_scroll.png"),
	preload("res://assets/ui/icons/rune_detail_ascension.png")]

var _tabs: Array[Button] = []
var _pages: Array[Control] = []
var _title: Label
var _title_frame: PanelContainer
var _subtabs: ProgressionTabs
var _gates: PackedInt32Array
var _shop: SoulShopScreen
var _resonance: ResonanceScreen
var _formation: FormationScreen
var _refinement: RefinementScreen


func configure(game: GameManagerNode, catalog: Dictionary, runes: Array[Dictionary], shop: SoulShopScreen) -> void:
	_shop = shop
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
	_pages.assign([_shop, _resonance, _formation, _refinement])
	_gates = [0, 1, catalog.awakening.forms.tu_linh.ts, catalog.awakening.rank_ts]


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	theme_type_variation = &"ProgressionPanel"
	size_flags_vertical = SIZE_EXPAND_FILL
	var body := UiParts.stack(self, 4)
	var heading := Control.new()
	_title_frame = UiParts.page_frame(body)
	_title_frame.add_child(heading)
	_title = UiParts.page_heading(heading, ICON)
	_subtabs = ProgressionTabs.new()
	body.add_child(_subtabs)
	_subtabs.build(TABS, _pages, _gates, ARTWORK)
	_tabs.assign(_subtabs.buttons.slice(1))
	_subtabs.selection_changed.connect(func(_index: int) -> void: _formation.clear_slot_selection())


func refresh(view: Dictionary) -> void:
	_title.text = tr("layer.rebirth")
	_subtabs.refresh(view.awakening.ts, view.reduced_motion)
	if _subtabs.selected == 0:
		_shop.refresh(view)
		return
	_resonance.refresh(view)
	if _subtabs.is_locked(2):
		_formation.clear_slot_selection()
	else:
		_formation.refresh(view)
	if not _subtabs.is_locked(3):
		_refinement.refresh(view)


func open_section(view: Dictionary, section: String) -> void:
	_subtabs.refresh(view.awakening.ts, view.reduced_motion)
	_subtabs._select(0 if section == "soul_shop" else 1)


func set_short(short: bool) -> void:
	_title_frame.visible = not short
	_subtabs.set_short(short, tr("layer.rebirth"), ICON)
