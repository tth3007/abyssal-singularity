class_name PurificationScreen
extends VBoxContainer

signal purchase_requested(quote: PurificationQuote)

const ART := {
	"star_realm": preload("res://assets/ui/icons/mvp2/purification/star_realm.png"),
	"nebula": preload("res://assets/ui/icons/mvp2/purification/nebula.png"),
	"star_orb": preload("res://assets/ui/icons/mvp2/purification/star_orb.png"),
	"crystal": preload("res://assets/ui/icons/mvp2/purification/crystal.png"),
}
const ENERGY := preload("res://assets/ui/icons/mvp2/purification/energy.png")
const MATTER := preload("res://assets/ui/icons/mvp2/dark_matter.png")
const MINT := Color("#a5f68a")

var _energy_title: Label
var _energy: Label
var _rate: Label
var _amplification: Label
var _rows: Dictionary[String, Dictionary] = {}
var _note: OrnamentalTextSeparator


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	add_theme_constant_override(&"separation", 4)
	var energy_box := UiParts.stack(UiParts.compact_inset(UiParts.page_frame(self), Vector2(10, 8)), 3)
	var row := UiParts.row(energy_box, 6)
	row.add_child(UiParts.icon(ENERGY, 44))
	var title := UiParts.stack(row, 2)
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	_energy_title = _value(title, 14)
	_energy_title.text = tr("purification.energy")
	_energy = _value(title, 19)
	_rate = _value(row, 13)
	_rate.modulate = MINT
	energy_box.add_child(UiParts.diamond_rule(3))
	_amplification = _value(energy_box, 15)
	_amplification.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_amplification.modulate = Color("#ffd273")
	var tiers := UiParts.stack(UiParts.compact_inset(UiParts.page_frame(self, true), Vector2(10, 8)), 3)
	for id: String in ART.keys():
		if not _rows.is_empty():
			tiers.add_child(UiParts.diamond_rule(7))
		_build_tier(tiers, id)
	_note = OrnamentalTextSeparator.new()
	_note.font_size = 12
	add_child(_note)
	_note.label.text = tr("purification.help")


func _value(parent: Container, size: int) -> Label:
	var label := UiParts.label("", size)
	label.clip_text = true
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.resized.connect(func() -> void: UiParts.fit_text(label, label.text, size))
	parent.add_child(label)
	return label


func _build_tier(parent: VBoxContainer, id: String) -> void:
	var row := UiParts.row(parent, 6)
	row.custom_minimum_size.y = 60
	row.size_flags_vertical = SIZE_EXPAND_FILL
	row.add_child(UiParts.icon(ART[id], 43))
	var details := UiParts.stack(row, 1)
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	details.size_flags_horizontal = SIZE_EXPAND_FILL
	var name_label := _value(details, 15)
	name_label.text = tr("purification." + id)
	var owned := _value(details, 13)
	var rate := _value(details, 12)
	rate.modulate = MINT
	var price := UiParts.button("")
	price.theme_type_variation = &"ShopPrice"
	price.custom_minimum_size = Vector2(72, 44)
	price.size_flags_vertical = SIZE_SHRINK_CENTER
	price.clip_text = true
	row.add_child(price)
	var price_row := UiParts.row(price, 3)
	price_row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	price_row.offset_left = 6
	price_row.offset_right = -6
	price_row.mouse_filter = MOUSE_FILTER_IGNORE
	price_row.alignment = BoxContainer.ALIGNMENT_CENTER
	price_row.add_child(UiParts.icon(MATTER, 16))
	var cost := _value(price_row, 13)
	cost.mouse_filter = MOUSE_FILTER_IGNORE
	cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rows[id] = {"name": name_label, "owned": owned, "rate": rate,
		"price": price, "cost": cost, "price_content": price_row, "quote": null}
	price.pressed.connect(func() -> void:
		var quote: PurificationQuote = _rows[id].quote
		if quote != null and quote.ok and not price.disabled:
			purchase_requested.emit(quote))


func refresh(view: Dictionary, game: GameManagerNode, active: bool) -> void:
	_note.label.text = tr("purification.help")
	UiParts.fit_text(_energy_title, tr("purification.energy"), 14)
	UiParts.fit_text(_energy, UiParts.wallet_number(view.energy), 19)
	UiParts.fit_text(_rate, tr("singularity.rate") % UiParts.wallet_number(view.tiers.crystal.output_per_second), 13)
	UiParts.fit_text(_amplification, tr("purification.amplification") % UiParts.coefficient_number(view.amplification), 15)
	for id: String in ART.keys():
		var row: Dictionary = _rows[id]
		var tier: Dictionary = view.tiers[id]
		var quote := game.preview_purification(id)
		row.quote = quote
		UiParts.fit_text(row.name, tr("purification." + id), 15)
		UiParts.fit_text(row.owned, tr("purification.owned") % UiParts.wallet_number(tier.owned), 13)
		UiParts.fit_text(row.rate, tr("singularity.rate") % UiParts.wallet_number(tier.output_per_second), 12)
		UiParts.fit_text(row.cost, UiParts.wallet_number(BigNumber.parse(str(quote.cost)).serialize()) if quote.cost > 0 else "—", 13)
		row.price.disabled = not active or not view.unlocked or not quote.ok
		row.price_content.modulate = Color("#aaa6c1") if row.price.disabled else Color.WHITE
		row.price.accessibility_name = tr("purification." + id) + " · " + tr("currency.dark_matter") + " " + str(quote.cost)
