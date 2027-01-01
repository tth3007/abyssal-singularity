class_name PhantomPurchasePanel
extends VBoxContainer

var _table := ComparisonTable.new()
var warning: CheckBox


func _ready() -> void:
	add_theme_constant_override(&"separation", 5)
	add_child(UiParts.thin_rule())
	var inset := UiParts.compact_inset(UiParts.page_frame(self), Vector2(10, 8))
	_table.caption_ratio = 0.55
	_table.caption_icons.assign([
		preload("res://assets/ui/icons/mvp2/purification/energy.png"),
		preload("res://assets/ui/concept/multiplier.png"),
	])
	inset.add_child(_table)
	var note := UiParts.wrapped("phantom.purchase_warning", 13)
	add_child(note)
	warning = CheckBox.new()
	warning.text = tr("phantom.suppress_warning")
	warning.add_theme_icon_override(&"unchecked", _check_icon(false))
	warning.add_theme_icon_override(&"checked", _check_icon(true))
	warning.add_theme_constant_override(&"h_separation", 8)
	warning.custom_minimum_size.y = 44
	add_child(warning)


func refresh(quote: PhantomQuote, controller: GamePhantomController) -> void:
	var rows: Array[Array] = [
		ComparisonTable.row("purification.energy", quote.before, quote.after),
		ComparisonTable.row("phantom.energy_amplification", controller.amplification(quote.before) if quote.before != null else null,
			controller.amplification(quote.after) if quote.after != null else null, "", "×"),
	]
	_table.display(rows)
	warning.text = tr("phantom.suppress_warning")

func _check_icon(checked: bool) -> ImageTexture:
	var mark := '<path d="M4 8l3 3 6-6" fill="none" stroke="#d9ffad" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>' if checked else ""
	var icon := Image.new()
	icon.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 16 16"><rect x="1" y="1" width="14" height="14" rx="2" fill="#1c102b" stroke="#b496d8" stroke-width="1.5"/>'+mark+'</svg>')
	return ImageTexture.create_from_image(icon)
