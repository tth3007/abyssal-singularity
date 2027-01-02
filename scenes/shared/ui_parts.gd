class_name UiParts
extends RefCounted


static func label(value: String = "", font_size: int = 14, muted: bool = false) -> Label:
	var node := Label.new()
	node.text = value
	node.add_theme_font_size_override(&"font_size", font_size)
	if muted:
		node.theme_type_variation = &"MutedLabel"
	return node


static func wrapped(value: String = "", font_size: int = 14, muted: bool = false) -> Label:
	var node := label(value, font_size, muted)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node


static func fit_text(node: Label, value: String, preferred_size: int) -> void:
	TextFit.fit_text(node, value, preferred_size)


static func text_width(node: Label, font_size: int) -> float:
	return TextFit.text_width(node, font_size)


static func fit_inline(labels: Array[Label], sizes: Array[int], available: float) -> void:
	TextFit.fit_inline(labels, sizes, available)

static func close_button() -> Button:
	var node := Button.new()
	node.theme_type_variation = &"CompactDismiss"
	node.custom_minimum_size = Vector2(48, 48)
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var no_focus := StyleBoxEmpty.new()
	node.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventScreenTouch or event is InputEventMouseButton:
			node.add_theme_stylebox_override(&"focus", no_focus)
	)
	node.focus_entered.connect(func() -> void:
		if not node.get_viewport().get_meta(&"pointer_input", false):
			node.remove_theme_stylebox_override(&"focus")
	)
	node.focus_exited.connect(func() -> void: node.remove_theme_stylebox_override(&"focus"))
	node.draw.connect(func() -> void:
		var center := node.size * 0.5
		var tint := node.get_theme_color(&"font_color")
		node.draw_line(center - Vector2(4, 4), center + Vector2(4, 4), tint, 1.5, true)
		node.draw_line(center + Vector2(-4, 4), center + Vector2(4, -4), tint, 1.5, true)
	)
	return node


static func page_frame(parent: Container, expand := false) -> PanelContainer:
	var frame := PanelContainer.new()
	frame.mouse_filter = Control.MOUSE_FILTER_PASS
	frame.theme_type_variation = &"ProgressionPair"
	if expand:
		frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(frame)
	return frame


static func compact_inset(parent: Container, minimum := Vector2(8, 6)) -> MarginContainer:
	var inset := MarginContainer.new()
	inset.mouse_filter = Control.MOUSE_FILTER_PASS
	var frame := parent.get_theme_stylebox(&"panel")
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		var safe_inset := minimum.x if side in [SIDE_LEFT, SIDE_RIGHT] else minimum.y
		inset.add_theme_constant_override(
			["margin_left", "margin_top", "margin_right", "margin_bottom"][side],
			maxi(0, ceili(safe_inset - frame.get_margin(side))))
	parent.add_child(inset)
	return inset


static func page_heading(frame: Control, texture: Texture2D, trailing: Control = null) -> Label:
	frame.custom_minimum_size.y = 48
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nebula_heading(frame)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var group := row(center, 6)
	group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	group.add_child(icon(texture, 34))
	var title := Label.new()
	title.theme_type_variation = &"PageHeading"
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	group.add_child(title)
	if trailing != null:
		frame.add_child(trailing)
		trailing.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
		var target := trailing.get_combined_minimum_size()
		trailing.offset_left = -target.x
		trailing.offset_right = 0
		trailing.offset_top = -target.y * 0.5
		trailing.offset_bottom = target.y * 0.5
	return title


static func button(value: String) -> Button:
	var node := Button.new()
	node.text = value
	node.custom_minimum_size = Vector2(48, 48)
	node.add_theme_font_size_override(&"font_size", 14)
	return node


static func icon(texture: Texture2D, side: float) -> TextureRect:
	var node := TextureRect.new()
	set_icon_art(node, texture)
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.custom_minimum_size = Vector2(side, side)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


# These legacy emblems have an ornamental square baked into the source.
# Keep the approved original resource, but render only its inner artwork in UI controls.
static var _inner_icons: Dictionary[String, AtlasTexture] = {}


static func set_icon_art(node: TextureRect, texture: Texture2D) -> void:
	if node.has_meta(&"inner_emblem"):
		node.material = null
		node.remove_meta(&"inner_emblem")
	node.texture = texture
	if texture == null or texture.resource_path not in [
		"res://assets/ui/icons/rebirth.png",
		"res://assets/ui/icons/mvp2/singularity.png",
		"res://assets/ui/icons/mvp2/dark_matter.png",
		"res://assets/ui/icons/mvp2/transcendence.png"]:
		return
	var path := texture.resource_path
	if not _inner_icons.has(path):
		var crop := AtlasTexture.new()
		crop.atlas = texture
		crop.region = Rect2(24, 27, 208, 202)
		crop.filter_clip = true
		_inner_icons[path] = crop
	node.texture = _inner_icons[path]
	var cutout := ShaderMaterial.new()
	cutout.shader = preload("res://assets/ui/frames/crystal_cutout.gdshader")
	cutout.set_shader_parameter(&"use_chroma", false)
	node.material = cutout
	node.set_meta(&"inner_emblem", true)


static func crystal(texture: Texture2D, side: float) -> TextureRect:
	var portrait := icon(null, side)
	set_crystal(portrait, texture)
	return portrait


static func set_crystal(portrait: TextureRect, texture: Texture2D) -> void:
	var crop := AtlasTexture.new()
	crop.atlas = texture
	crop.region = Rect2(37, 34, 182, 190)
	crop.filter_clip = true
	portrait.texture = crop
	var cutout := ShaderMaterial.new()
	cutout.shader = preload("res://assets/ui/frames/crystal_cutout.gdshader")
	portrait.material = cutout


static func trim_gem(parent: Control, inset: float = 0.0) -> void:
	var gem := icon(preload("res://assets/ui/frames/trim_gem.svg"), 0)
	parent.add_child(gem)
	gem.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	gem.offset_left = -8
	gem.offset_right = 8
	gem.offset_top = inset - 4
	gem.offset_bottom = inset + 6


static func art(parent: Control, texture: Texture2D, opacity: float) -> TextureRect:
	var node := icon(texture, 0)
	parent.add_child(node, false, Node.INTERNAL_MODE_FRONT)
	node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	node.modulate.a = opacity
	return node


static func nebula_heading(parent: Control) -> void:
	var sky := art(parent, preload("res://assets/ui/concept/heading_nebula.png"), 0.70)
	sky.show_behind_parent = true
	sky.stretch_mode = TextureRect.STRETCH_SCALE
	sky.self_modulate = Color(1, 0.87, 1)
	feather_nebula(sky, Vector2(10, 8))
	parent.draw.connect(func() -> void:
		var y := parent.size.y - 0.5
		parent.draw_line(Vector2(1, y), Vector2(parent.size.x - 1, y), Color("#674b7d"))
	)


static func feather_nebula(node: Control, feather: Vector2) -> void:
	var fade := ShaderMaterial.new()
	fade.shader = preload("res://assets/ui/backgrounds/nebula_feather.gdshader")
	fade.set_shader_parameter(&"feather", feather)
	node.material = fade
	var update_size := func() -> void: fade.set_shader_parameter(&"draw_size", node.size)
	node.resized.connect(update_size)
	update_size.call()


static func stack(parent: Node, gap: int = 8) -> VBoxContainer:
	var node := VBoxContainer.new()
	node.mouse_filter = Control.MOUSE_FILTER_PASS
	node.add_theme_constant_override(&"separation", gap)
	parent.add_child(node)
	return node


static func row(parent: Node, gap: int = 6) -> HBoxContainer:
	var node := HBoxContainer.new()
	node.mouse_filter = Control.MOUSE_FILTER_PASS
	node.add_theme_constant_override(&"separation", gap)
	parent.add_child(node)
	return node


const IDLE_SUFFIXES := ["K", "M", "B", "T", "Qa", "Qu", "Sx", "Sp", "Oc", "No",
	"Dc", "UDc", "DDc", "TDc", "QaDc", "QuDc", "SxDc", "SpDc", "OcDc", "NoDc", "Vg"]


static func number(value: Dictionary, decimals := 1, large_decimals := 1, keep_tier := false) -> String:
	var amount := BigNumber.deserialize(value)
	if amount == null:
		return "—"
	var normalized := amount.serialize()
	var mantissa: String = normalized.m
	var exponent := int(normalized.e)
	if mantissa == "0" or (exponent >= -decimals and exponent < 3):
		var small := _print_fixed(_rounded_units(mantissa, exponent + 1, decimals), decimals)
		return "1K" if small == "1000" else small
	if exponent >= 3 and exponent < 66:
		var group := floori(exponent / 3.0) - 1
		var scaled := _rounded_thousandths(mantissa, 1 + exponent % 3, large_decimals)
		if scaled < 1000000 or keep_tier:
			if keep_tier:
				scaled = mini(scaled, 1000000 - int(pow(10, 3 - large_decimals)))
			return _print_thousandths(scaled) + IDLE_SUFFIXES[group]
		if group + 1 < IDLE_SUFFIXES.size():
			return "1" + IDLE_SUFFIXES[group + 1]
		return "1e66"
	var scientific := _rounded_thousandths(mantissa, 1, large_decimals)
	if scientific == 10000 and exponent < BigNumber.MAX_EXP:
		scientific = 1000
		exponent += 1
	return "%se%d" % [_print_thousandths(scientific), exponent]


static func _rounded_units(mantissa: String, whole_digits: int, decimals: int) -> int:
	# Decimal half-up using normalized digits: no binary tie-rounding or epsilon.
	var count := whole_digits + decimals
	var digits := mantissa.replace(".", "").rpad(count + 1, "0")
	return digits.left(count).to_int() + int(digits.substr(count, 1).to_int() >= 5)


static func _rounded_thousandths(mantissa: String, whole_digits: int, decimals := 3) -> int:
	return _rounded_units(mantissa, whole_digits, decimals) * int(pow(10, 3 - decimals))


@warning_ignore("integer_division")
static func _print_fixed(value: int, decimals: int) -> String:
	if decimals == 0:
		return str(value)
	var scale := int(pow(10, decimals))
	return ("%d.%s" % [value / scale, str(value % scale).lpad(decimals, "0")]).rstrip("0").trim_suffix(".")


static func _print_thousandths(value: int) -> String:
	return _print_fixed(value, 3)


static func localized_decimal(value: String) -> String:
	return value.replace(".", ",") if TranslationServer.get_locale().begins_with("vi") else value


static func localized_number(value: Dictionary, decimals := 1) -> String:
	return localized_decimal(number(value, decimals, mini(decimals, 3)))


static func compact_number(value: Dictionary, narrow := false) -> String:
	var exponent := String(value.get("e", ""))
	var digits := exponent.trim_prefix("-")
	if digits.length() <= 7:
		return wallet_number(value)
	# Keep even a 19-digit exponent readable in a wallet. Notes keep the full exponent.
	var sign_prefix := "-" if exponent.begins_with("-") else ""
	var short_exponent := "%s%se%d" % [sign_prefix, digits.left(1), digits.length() - 1] if narrow else \
		"%s%s.%se%d" % [sign_prefix, digits.left(1), digits.substr(1, 1), digits.length() - 1]
	return localized_decimal("%.1fe(%s)" % [String(value.m).to_float(), short_exponent])


# Localized shared one-decimal display for resources/rates; never round a nonzero tiny rate to zero.
# Exponents and explicitly precise small effects retain meaningful digits (owner QA 1.2.2).
static func rate_number(value: float) -> String:
	var amount := BigNumber.from_factor(value)
	return wallet_number(amount.serialize()) if amount != null else "—"


# Display-only conversion. Keep the original rate in the domain snapshot.
static func hourly_number(rate: Dictionary, compact := false) -> String:
	var source := BigNumber.deserialize(rate)
	var amount := source.mul(BigNumber.parse("3600")) if source != null else null
	if amount == null:
		return "—"
	if amount.compare(BigNumber.new()) > 0 and amount.compare(BigNumber.parse("0.1")) < 0:
		return "<" + localized_decimal("0.1")
	return compact_number(amount.serialize()) if compact else wallet_number(amount.serialize())


static func speed_number(value: float) -> String:
	var amount := BigNumber.from_factor(value)
	return localized_decimal(number(amount.serialize(), 2 if value < 1.0 else 1, 1)) if amount != null else "—"


static func coefficient_number(value: float, precise := false, decimals := 1) -> String:
	if not is_finite(value):
		return "—"
	var magnitude := absf(value)
	if precise and magnitude >= 0.0001 and magnitude < 1000.0:
		return localized_decimal(String.num(value, 4).trim_suffix(".0"))
	var amount := BigNumber.from_factor(magnitude)
	if amount == null:
		return "—"
	var formatted := localized_decimal(number(amount.serialize(), 4 if precise else decimals, decimals))
	return ("-" if value < 0.0 else "") + formatted


static func wallet_number(value: Dictionary) -> String:
	# Display precision only: no mutation of BigNumber or its saved mantissa.
	return localized_decimal(number(value, 1, 1))


static func amount(amount_value: BigNumber) -> String:
	return number(amount_value.serialize()) if amount_value != null else "—"


static func rune_name(entry: Dictionary) -> String:
	var key := "rune.%s.name" % entry.id
	var translated := TranslationServer.translate(key)
	return entry.name if translated == key else String(translated)


static func grab_navigation_focus(control: Control) -> void:
	if not control.get_viewport().get_meta(&"pointer_input", false):
		control.grab_focus()


static func diamond_rule(height := 7.0) -> Control:
	var rule := Control.new()
	rule.custom_minimum_size.y = height
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.draw.connect(func() -> void:
		var mid := rule.size * Vector2(0.5, 0.5)
		var tint := Color("#9a76ad")
		rule.draw_line(Vector2(0, mid.y), Vector2(rule.size.x, mid.y), Color(tint, 0.62), 1.0, true)
		rule.draw_colored_polygon(PackedVector2Array([
			mid + Vector2.LEFT * 3, mid + Vector2.UP * minf(2.0, height * 0.5),
			mid + Vector2.RIGHT * 3, mid + Vector2.DOWN * minf(2.0, height * 0.5),
		]), tint)
	)
	return rule


static func thin_rule() -> ColorRect:
	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = Color("#795c90", 0.60)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rule


static func padlock() -> Control:
	var icon := Control.new()
	icon.custom_minimum_size = Vector2(16, 16)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.draw.connect(func() -> void:
		var center := icon.size * 0.5
		var tint := Color("#a79bb3")
		icon.draw_arc(center + Vector2(0, -2), 3.5, PI, TAU, 16, tint, 1.5, true)
		icon.draw_rect(Rect2(center + Vector2(-5, -2), Vector2(10, 8)), tint)
		icon.draw_circle(center + Vector2(0, 1.5), 1.1, Color("#241a32"), true, -1, true)
	)
	return icon
