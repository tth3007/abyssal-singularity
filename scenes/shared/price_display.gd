class_name PriceDisplay
extends RefCounted
## Display-only fitting of purchase prices without cutting the unit or changing the quote.


static func fit(button: Button, value: Dictionary, preferred := 11) -> void:
	var padding := maxf(button.get_theme_stylebox(&"normal").get_minimum_size().x,
		button.get_theme_stylebox(&"disabled").get_minimum_size().x)
	var icon_width := 0.0
	if button.icon != null:
		icon_width = float(button.get_theme_constant(&"icon_max_width"))
		if icon_width <= 0.0:
			icon_width = float(button.icon.get_width())
		icon_width += button.get_theme_constant(&"h_separation")
	var available := button.size.x - padding - icon_width - 2.0
	if available <= 0.0:
		return
	if _fit_caption(button, value, available, preferred):
		return
	if button.icon != null:
		# The entire unit matters more than a decorative price icon on a narrow row.
		button.icon = null
		if _fit_caption(button, value, available + icon_width, preferred):
			return
	# Extreme scientific exponents retain their complete compact scientific unit.
	button.text = UiParts.compact_number(value, true)
	button.add_theme_font_size_override(&"font_size", 8)


static func fit_amount_label(label: Label, value: Dictionary, preferred := 11) -> void:
	var full := UiParts.wallet_number(value)
	label.tooltip_text = full
	label.accessibility_name = full
	var font := label.get_theme_font(&"font")
	var available := label.size.x - 2.0
	var suffix := _suffix(UiParts.localized_decimal(UiParts.number(value, 1, 1, true)))
	for decimals: int in [1, 0]:
		var caption := UiParts.localized_decimal(UiParts.number(value, decimals, decimals, true))
		if not suffix.is_empty() and _suffix(caption) != suffix:
			caption = _trim_fraction(UiParts.localized_decimal(UiParts.number(value, 1, 1, true)), decimals, suffix)
		for font_size: int in range(preferred, 9, -1):
			if font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= available:
				label.text = caption
				label.add_theme_font_size_override(&"font_size", font_size)
				label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
				return
	# An exceptional exponent uses the existing compact scientific notation;
	# the exact display value remains accessible. Never slice a tier suffix.
	var compact := UiParts.compact_number(value, true)
	UiParts.fit_text(label, compact, 10)
	label.tooltip_text = full
	label.accessibility_name = full


static func _fit_caption(button: Button, value: Dictionary, available: float, preferred: int) -> bool:
	var font := button.get_theme_font(&"font")
	var suffix := _suffix(UiParts.localized_decimal(UiParts.number(value, 1, 1, true)))
	for decimals: int in [1, 0]:
		var caption := UiParts.localized_decimal(UiParts.number(value, decimals, decimals, true))
		# At e.g. 999.99QaDc, rounding to a new unit would hide the actual tier.
		if not suffix.is_empty() and _suffix(caption) != suffix:
			caption = _trim_fraction(UiParts.localized_decimal(UiParts.number(value, 1, 1, true)), decimals, suffix)
		for font_size: int in range(preferred, 7, -1):
			if font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= available:
				button.text = caption
				button.add_theme_font_size_override(&"font_size", font_size)
				return true
	return false


static func _suffix(text: String) -> String:
	for i: int in text.length():
		if text[i] not in "0123456789,.-+":
			return text.substr(i)
	return ""


static func _trim_fraction(text: String, decimals: int, suffix: String) -> String:
	var numeric := text.trim_suffix(suffix)
	var separator := "," if numeric.contains(",") else "."
	var parts := numeric.split(separator)
	if parts.size() != 2:
		return text
	return parts[0] + (separator + parts[1].left(decimals) if decimals > 0 else "") + suffix
