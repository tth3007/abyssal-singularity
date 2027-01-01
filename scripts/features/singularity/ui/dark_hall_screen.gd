class_name DarkHallScreen
extends VBoxContainer

signal purchase_requested(quote: DarkHallQuote)

const MATTER := preload("res://assets/ui/icons/mvp2/dark_matter.png")
const ART := {
	"matter_reward": MATTER,
	"purification_discount": preload("res://assets/ui/icons/mvp2/purification/purification.png"),
	"energy_yield": preload("res://assets/ui/icons/mvp2/purification/energy.png"),
	"convergence_yield": preload("res://assets/ui/icons/mvp2/singularity.png"),
}
var _rows: Dictionary[String, Dictionary] = {}


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	add_theme_constant_override(&"separation", 4)
	var list := UiParts.stack(UiParts.compact_inset(UiParts.page_frame(self, true), Vector2(10, 8)), 3)
	for id: String in ART:
		if not _rows.is_empty():
			list.add_child(UiParts.diamond_rule(7))
		_build_row(list, id)


func _build_row(parent: VBoxContainer, id: String) -> void:
	var row := UiParts.row(parent, 5)
	row.custom_minimum_size.y = 64
	row.add_child(UiParts.icon(ART[id], 32))
	var details := UiParts.stack(row, 2)
	details.size_flags_horizontal = SIZE_EXPAND_FILL
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	var name_label := _label(details, 14)
	var level := _label(details, 12)
	var effect := _label(details, 12)
	effect.modulate = Color("#a5f68a")
	var price := UiParts.button("")
	price.theme_type_variation = &"ShopPrice"
	price.custom_minimum_size = Vector2(72, 44)
	price.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(price)
	var price_row := UiParts.row(price, 3)
	price_row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	price_row.offset_left = 6
	price_row.offset_right = -6
	price_row.mouse_filter = MOUSE_FILTER_IGNORE
	price_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var crystal := UiParts.icon(MATTER, 16)
	price_row.add_child(crystal)
	var cost := _label(price_row, 13)
	cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rows[id] = {"name": name_label, "level": level, "effect": effect, "price": price,
		"price_row": price_row, "crystal": crystal, "cost": cost, "quote": null}
	price.pressed.connect(func() -> void:
		var quote: DarkHallQuote = _rows[id].quote
		if quote != null and quote.ok and not price.disabled:
			purchase_requested.emit(quote))


func _label(parent: Container, font_size: int) -> Label:
	var label := UiParts.label("", font_size)
	label.clip_text = true
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.resized.connect(func() -> void: UiParts.fit_text(label, label.text, font_size))
	parent.add_child(label)
	return label


func refresh(view: Dictionary, game: GameManagerNode, active: bool) -> void:
	for item: Dictionary in view.rows:
		var id: String = item.id
		var row := _rows[id]
		var quote := game.preview_dark_hall(id)
		row.quote = quote
		UiParts.fit_text(row.name, tr("dark_hall." + id), 14)
		UiParts.fit_text(row.level, tr("dark_hall.level") % [item.level, item.cap], 12)
		var factor := 1 if id == "matter_reward" else 10
		var sign_text := "−" if id == "purification_discount" else "+"
		var value := "%s%d" % [sign_text if item.before != 0 else "", item.before * factor]
		if item.level < item.cap:
			value += " → %s%d" % [sign_text if item.after != 0 else "", item.after * factor]
		var effect := tr("dark_hall.effect." + id) % value
		UiParts.fit_text(row.effect, effect if item.unlocked else tr("purification.unlock") % item.gate, 12)
		row.effect.modulate = Color("#a5f68a") if item.unlocked else Color("#aaa6c1")
		row.price.disabled = not active or not quote.ok
		row.crystal.visible = quote.cost > 0 and item.unlocked
		var cost := str(quote.cost) if quote.cost > 0 and item.unlocked else ("MAX" if item.level >= item.cap else "—")
		UiParts.fit_text(row.cost, cost, 13)
		row.price_row.modulate = Color("#aaa6c1") if row.price.disabled else Color.WHITE
		row.price.accessibility_name = tr("dark_hall." + id) + " · " + cost
