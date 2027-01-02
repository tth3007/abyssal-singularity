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
const AMPLIFIER := preload("res://assets/ui/concept/multiplier.png")
const MATTER := preload("res://assets/ui/icons/mvp2/dark_matter.png")
const MINT := Color("#a5f68a")

var _amplification: Label
var _rows: Dictionary[String, Dictionary] = {}


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	add_theme_constant_override(&"separation", 4)
	var energy_box := UiParts.stack(UiParts.compact_inset(UiParts.page_frame(self), Vector2(10, 8)), 3)
	var boost := UiParts.row(energy_box, 4)
	boost.alignment = BoxContainer.ALIGNMENT_CENTER
	boost.add_child(UiParts.icon(AMPLIFIER, 20))
	_amplification = _value(boost, 14)
	_amplification.size_flags_horizontal = SIZE_SHRINK_CENTER
	_amplification.clip_text = false
	_amplification.modulate = Color("#ffd273")
	var tiers := UiParts.stack(UiParts.compact_inset(UiParts.page_frame(self, true), Vector2(10, 8)), 3)
	var display_order := ART.keys()
	display_order.reverse()
	for id: String in display_order:
		if not _rows.is_empty():
			tiers.add_child(UiParts.diamond_rule(7))
		_build_tier(tiers, id)


func _value(parent: Container, size: int) -> Label:
	var label := UiParts.label("", size)
	label.clip_text = true
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.resized.connect(func() -> void: UiParts.fit_text(label, label.text, size))
	parent.add_child(label)
	return label


func _build_tier(parent: VBoxContainer, id: String) -> void:
	var block := UiParts.stack(parent, 1)
	block.size_flags_vertical = SIZE_EXPAND_FILL
	var row := UiParts.row(block, 6)
	row.custom_minimum_size.y = 58
	row.size_flags_vertical = SIZE_EXPAND_FILL
	row.add_child(UiParts.icon(ART[id], 43))
	var details := UiParts.stack(row, 1)
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	details.size_flags_horizontal = SIZE_EXPAND_FILL
	var name_label := _value(details, 14)
	name_label.text = tr("purification." + id)
	var owned := _value(details, 12)
	var rate := _value(details, 11)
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
	# Keep the downstream line aligned with the labels; give it the width below
	# the price button too, so a full localized output never obscures the action.
	var output_row := UiParts.row(block, 3)
	var indent := Control.new()
	indent.custom_minimum_size.x = 46
	indent.mouse_filter = MOUSE_FILTER_IGNORE
	output_row.add_child(indent)
	output_row.add_child(UiParts.label("→", 11, true))
	var index := ART.keys().find(id)
	var target: String = ART.keys()[index + 1] if index + 1 < ART.size() else "energy"
	var output_icon := UiParts.icon(ART.get(target, ENERGY), 14)
	output_row.add_child(output_icon)
	var output := _value(output_row, 11)
	output.theme_type_variation = &"MutedLabel"
	output.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	output.clip_text = false
	_rows[id] = {"name": name_label, "owned": owned, "rate": rate,
		"output": output, "output_icon": output_icon, "target": target,
		"price": price, "cost": cost, "price_content": price_row, "quote": null}
	price.pressed.connect(func() -> void:
		var quote: PurificationQuote = _rows[id].quote
		if quote != null and quote.ok and not price.disabled:
			purchase_requested.emit(quote))


func refresh(view: Dictionary, game: GameManagerNode, active: bool) -> void:
	_amplification.text = "×" + UiParts.coefficient_number(view.amplification)
	_amplification.accessibility_name = tr("purification.amplification") % UiParts.coefficient_number(view.amplification)
	_amplification.accessibility_description = tr("purification.help")
	var incoming := BigNumber.new().serialize()
	for id: String in ART.keys():
		var row: Dictionary = _rows[id]
		var tier: Dictionary = view.tiers[id]
		var quote := game.preview_purification(id)
		row.quote = quote
		UiParts.fit_text(row.name, tr("purification." + id), 14)
		UiParts.fit_text(row.owned, tr("purification.owned") % UiParts.wallet_number(tier.owned), 12)
		UiParts.fit_text(row.rate, tr("purification.rate_hour") % UiParts.hourly_number(incoming), 11)
		UiParts.fit_text(row.output, tr("purification.output_hour") % [
			tr("purification." + row.target), UiParts.hourly_number(tier.output_per_second)], 11)
		# The preceding tier produces this resource; this tier produces the next.
		incoming = tier.output_per_second
		UiParts.fit_text(row.cost, UiParts.wallet_number(BigNumber.parse(str(quote.cost)).serialize()) if quote.cost > 0 else "—", 13)
		row.price.disabled = not active or not view.unlocked or not quote.ok
		row.price_content.modulate = Color("#aaa6c1") if row.price.disabled else Color.WHITE
		row.price.accessibility_name = tr("purification." + id) + " · " + tr("currency.dark_matter") + " " + str(quote.cost)
