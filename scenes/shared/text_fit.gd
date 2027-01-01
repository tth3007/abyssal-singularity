class_name TextFit
extends RefCounted


static func fit_text(node: Label, value: String, preferred_size: int) -> void:
	node.text = value
	node.tooltip_text = value
	node.accessibility_name = value
	var font := node.get_theme_font(&"font")
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, preferred_size).x
	if width > 0.0 and node.size.x > 0.0:
		var fitted := int(preferred_size * node.size.x / width)
		var font_size := clampi(fitted, 10, maxi(10, preferred_size))
		node.add_theme_font_size_override(&"font_size", font_size)
		# Wrapped explanations already own their height. Fixed rows keep their
		# geometry, exposing an explicit ellipsis and full tooltip instead of silent slicing.
		if node.autowrap_mode == TextServer.AUTOWRAP_OFF:
			node.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS if text_width(node, font_size) > node.size.x + 0.5 else TextServer.OVERRUN_NO_TRIMMING


static func text_width(node: Label, font_size: int) -> float:
	return ceilf(node.get_theme_font(&"font").get_string_size(
		node.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)


static func fit_inline(labels: Array[Label], sizes: Array[int], available: float) -> void:
	if available <= 0.0:
		return
	# The parent assigns the row's width. Only the labels share its text budget.
	var reduction := 0
	var widths := PackedFloat32Array()
	widths.resize(labels.size())
	while true:
		var total := 0.0
		for index: int in labels.size():
			widths[index] = text_width(labels[index], maxi(10, sizes[index] - reduction))
			total += widths[index]
		if total <= available or reduction >= sizes.max() - 10:
			break
		reduction += 1
	var total_width := 0.0
	for width: float in widths:
		total_width += width
	for index: int in labels.size():
		var caption := labels[index]
		caption.add_theme_font_size_override(&"font_size", maxi(10, sizes[index] - reduction))
		var allocated := widths[index] if total_width <= available else floorf(widths[index] * available / total_width)
		caption.custom_minimum_size.x = maxf(0.0, allocated)
		caption.autowrap_mode = TextServer.AUTOWRAP_OFF
		caption.clip_text = true
		caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS if allocated < widths[index] else TextServer.OVERRUN_NO_TRIMMING

