class_name BreakthroughComparison
extends PanelContainer
## Values come exclusively from the live display-only quote supplied by core.

var table: ComparisonTable


func _ready() -> void:
	theme_type_variation = &"ProgressionPanel"
	table = ComparisonTable.new()
	table.caption_ratio = 1.75
	table.column_gap = 3
	table.wrap_long_cells = true
	table.new_heading_key = "singularity.after_breakthrough"
	UiParts.compact_inset(self, Vector2(8, 6)).add_child(table)
	hide()


func refresh(quote: BreakthroughQuote, read_only: bool) -> void:
	visible = not read_only and not quote.now.is_empty() and not quote.after.is_empty()
	if not visible:
		return
	var before := quote.now
	var after := quote.after
	var rows: Array[Array] = [
		ComparisonTable.row("singularity.permanent_income", float(before.income_factor), float(after.income_factor), "", "×"),
	]
	if int(after.matter_factor) > 0:
		rows.append(ComparisonTable.row("singularity.matter_factor", int(before.matter_factor), int(after.matter_factor), "", "×"))
	if before.rank_cap != after.rank_cap:
		rows.append(ComparisonTable.row("singularity.rank_limit", int(before.rank_cap), int(after.rank_cap)))
	if not after.threshold.is_empty():
		rows.append(ComparisonTable.row("singularity.gate_threshold", BigNumber.deserialize(before.threshold), BigNumber.deserialize(after.threshold), "", "", true))
	rows.append(ComparisonTable.row("singularity.first_rebirth_gate", BigNumber.deserialize(before.rebirth_threshold), BigNumber.deserialize(after.rebirth_threshold), "", "", true))
	table.display(rows)
