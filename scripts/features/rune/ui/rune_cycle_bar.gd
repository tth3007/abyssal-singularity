class_name RuneCycleBar
extends HBoxContainer

var bar: CosmicProgress
var remaining: Label


func _ready() -> void:
	add_theme_constant_override(&"separation", 8)
	bar = CosmicProgress.new()
	bar.max_value = 1.0
	bar.custom_minimum_size.y = 8
	bar.size_flags_horizontal = SIZE_EXPAND_FILL
	bar.size_flags_vertical = SIZE_SHRINK_CENTER
	add_child(bar)
	remaining = UiParts.label("", 13)
	remaining.custom_minimum_size.x = 48
	remaining.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(remaining)


func refresh(phase: float, seconds: float, period: float, tint: Color) -> void:
	bar.tint = tint
	bar.display_fraction(1.0 if period <= 1.0 else phase)
	var full := tr("status.not_producing")
	remaining.text = full
	if seconds >= 0.0:
		var value := UiParts.localized_decimal("%.1f" % (ceilf(seconds * 10.0) / 10.0))
		remaining.text = tr("rune.cycle_short") % value
		full = tr("rune.cycle_seconds") % value
	bar.accessibility_name = tr("stat.cycle")
	bar.accessibility_description = full
	remaining.accessibility_name = full
