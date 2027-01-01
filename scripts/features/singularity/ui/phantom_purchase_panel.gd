class_name PhantomPurchasePanel
extends VBoxContainer

var _table := ComparisonTable.new()
var warning: CheckBox


func _ready() -> void:
	add_theme_constant_override(&"separation", 5)
	add_child(UiParts.thin_rule())
	var inset := UiParts.compact_inset(UiParts.page_frame(self), Vector2(10, 8))
	inset.add_child(_table)
	var note := UiParts.wrapped("phantom.purchase_warning", 13)
	add_child(note)
	warning = CheckBox.new()
	warning.text = tr("phantom.suppress_warning")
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
