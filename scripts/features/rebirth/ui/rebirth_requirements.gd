class_name RebirthRequirements
extends VBoxContainer

const ART := {
	"essence": preload("res://assets/ui/concept/essence.png"),
	"open": preload("res://assets/ui/concept/compass.png"),
	"ascension": preload("res://assets/ui/icons/rune_detail_ascension.png"),
	"defaults": preload("res://assets/ui/icons/nav_resonance.png"),
	"form": preload("res://assets/ui/icons/nav_array.png"),
}

var _progress: Label
var _bar: CosmicProgress
var _conditions: VBoxContainer
var _rows: Array[Dictionary] = []


func _ready() -> void:
	add_theme_constant_override(&"separation", 4)
	_progress = UiParts.label("", 13)
	_progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_progress)
	_conditions = UiParts.stack(UiParts.page_frame(self), 0)
	_bar = CosmicProgress.new()
	_bar.custom_minimum_size.y = 10
	add_child(_bar)


func refresh(quote: RebirthQuote) -> void:
	var count := quote.requirements.size()
	while _rows.size() < count:
		_add_row()
	var met := 0
	for index: int in _rows.size():
		_rows[index].row.visible = index < count
		if index < count:
			var item := quote.requirements[index]
			_display_row(_rows[index], item)
			met += int(item.met)
	_progress.text = tr("awakening.requirement_progress") % [quote.cycle + 1, met, count] if count > 0 else ""
	_bar.visible = count > 0
	if count > 0:
		_bar.display_fraction(float(met) / count)
		_bar.accessibility_name = _progress.text


func _add_row() -> void:
	var row := UiParts.row(_conditions, 4)
	row.custom_minimum_size.y = 31
	var icon := UiParts.icon(null, 21)
	row.add_child(icon)
	var caption := UiParts.label("", 12)
	caption.clip_text = true
	caption.size_flags_horizontal = SIZE_EXPAND_FILL
	caption.resized.connect(func() -> void: UiParts.fit_text(caption, caption.text, 12))
	row.add_child(caption)
	var amounts := UiParts.label("", 12)
	row.add_child(amounts)
	var status := UiParts.label("", 14)
	row.add_child(status)
	_rows.append({"row": row, "icon": icon, "caption": caption, "amounts": amounts, "status": status})


func _display_row(row: Dictionary, item: Dictionary) -> void:
	row.icon.texture = ART[item.kind]
	var caption := tr("awakening.requirement." + item.kind)
	if item.kind == "ascension":
		caption = caption % item.level
	UiParts.fit_text(row.caption, caption, 12)
	row.amounts.text = "%s / %s" % [_amount(item.current), _amount(item.required)]
	row.status.text = "✓" if item.met else "×"
	row.status.accessibility_name = tr("awakening.met" if item.met else "awakening.unmet")
	var color := AwakeningDisplay.MINT if item.met else Color("#f0a9b2")
	row.status.modulate = color
	row.amounts.modulate = color


func _amount(value: Variant) -> String:
	if value is Dictionary:
		return UiParts.localized_number(value)
	return str(value)
