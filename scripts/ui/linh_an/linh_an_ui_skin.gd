class_name LinhAnUISkin
extends RefCounted

## Shared visual tokens for approved Linh Ấn VI concept v2. Visual styles only.
const FONT: Font = preload("res://assets/fonts/NotoSerif-Regular.ttf")
const V3 := "res://assets/v3/linh_an/"
const UI := "res://assets/ui/"
const ESSENCE: Texture2D = preload("res://assets/ui/concept/core.png")
const ASCEND: Texture2D = preload("res://assets/ui/icons/rune_detail_ascension.png")
const EXCHANGE: Texture2D = preload("res://assets/v3/linh_an/actions/exchange.png")
const SETTINGS: Texture2D = preload("res://assets/ui/concept/settings.png")
const PANEL: Texture2D = preload("res://assets/ui/concept/panel.png")
const GLOW: Texture2D = preload("res://assets/ui/concept/button_glow.png")
const MODE: Texture2D = preload("res://assets/ui/concept/mode_dark.png")
const SILVER: Texture2D = preload("res://assets/ui/concept/button_silver.png")
const BG: Texture2D = preload("res://assets/ui/backgrounds/rune_orbit_nebula.png")
const GEM: Texture2D = preload("res://assets/ui/frames/trim_gem.svg")
const INK := Color("#f5edf9")
const MUTED := Color("#b3a3c7")
const LOCKED := Color("#807292")
const RED := Color("#ff8589")
const GOLD := Color("#ebc276")
const GREEN := Color("#b5ee79")
const LINE := Color("#72578d")
const DIVIDER := Color("#4c3c60")
const PALETTE := [
	Color("#e7c055"), Color("#77db65"), Color("#67c5fd"),
	Color("#ff9739"), Color("#ef9cbd"), Color("#ffe89c"),
	Color("#b48bf7"), Color("#ec606e"), Color("#72e1e0")
]
const NAV_TEXTURES: Array[Texture2D] = [
	preload("res://assets/ui/icons/nav_runes_fantasy.png"),
	preload("res://assets/ui/icons/rebirth.png"),
	preload("res://assets/ui/icons/mvp2/singularity.png"),
	preload("res://assets/ui/icons/nav_devour.png"),
	preload("res://assets/ui/icons/nav_eternity.png")
]
const NAV_NAMES := ["Linh Ấn", "Tái Sinh", "Dị Điểm", "Thiên Thực", "Vĩnh Hằng"]


static func place(control: Control, parent: Control, at: Rect2) -> Control:
	parent.add_child(control)
	control.position = at.position
	control.size = at.size
	return control


static func region(parent: Control, at: Rect2) -> Control:
	var control := Control.new()
	control.mouse_filter = Control.MOUSE_FILTER_PASS
	return place(control, parent, at)


static func panel(parent: Control, at: Rect2) -> Panel:
	var p := Panel.new()
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	place(p, parent, at)
	panel_art(p)
	return p


static func panel_art(p: Panel, texture_: Texture2D = PANEL, source_margin := 15,
		logical_margin := 7.0, tint: Color = Color.WHITE) -> void:
	## Approved concept uses 15->7 logical px for panel corners and 8->5 for
	## buttons. Reusing the NinePatchRect preserves margins without stretching.
	var patch := p.get_node_or_null("PanelArt") as NinePatchRect
	if patch == null:
		p.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		patch = NinePatchRect.new()
		patch.name = "PanelArt"
		patch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(patch)
		p.move_child(patch, 0)
		p.resized.connect(func() -> void: patch.size = p.size / patch.scale)
	patch.texture = texture_
	patch.modulate = tint
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		patch.set_patch_margin(side, source_margin)
	patch.scale = Vector2.ONE * (logical_margin / float(source_margin))
	patch.size = p.size / patch.scale


static func picture(parent: Control, texture: Texture2D, at: Rect2) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(icon, parent, at)
	return icon


static func texture(kind: String, id: String) -> Texture2D:
	return load(V3 + kind + "/" + id + ".png") as Texture2D


static func label(parent: Control, value: String, at: Rect2, font_size: int = 12,
		color: Color = INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var control := Label.new()
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.horizontal_alignment = align
	control.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	control.clip_text = true
	control.add_theme_font_override("font", FONT)
	control.add_theme_font_size_override("font_size", font_size)
	control.add_theme_color_override("font_color", color)
	place(control, parent, at)
	fit(control, value, font_size, color)
	return control


static func fit(control: Label, value: String, font_size: int = 12,
		color: Color = INK) -> void:
	control.text = value
	control.add_theme_color_override("font_color", color)
	var fitted := font_size
	while fitted > 10 and FONT.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, fitted).x > control.size.x:
		fitted -= 1
	control.add_theme_font_size_override("font_size", fitted)
	control.tooltip_text = value
	control.accessibility_name = value


static func fill(parent: Control, at: Rect2, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(rect, parent, at)
	return rect


static func rule(parent: Control, y: float, width: float, x: float = 0, gem := true) -> void:
	fill(parent, Rect2(x, y, width, 0.7), LINE)
	if gem:
		picture(parent, GEM, Rect2(x + width / 2 - 3, y - 3, 6, 6))


## Native Button handles keyboard/accessibility and touch; visual can be smaller than hitbox.
static func button(parent: Control, at: Rect2, value: String = "",
		selected := false, action := true, texture_icon: Texture2D = null,
		visual_size: Vector2 = Vector2.ZERO, guard_drag := false) -> Button:
	var b: Button = LinhAnScrollButton.new() if guard_drag else Button.new()
	b.mouse_filter = Control.MOUSE_FILTER_PASS if guard_drag else Control.MOUSE_FILTER_STOP
	b.focus_mode = Control.FOCUS_ALL
	b.clip_contents = true
	var empty := StyleBoxEmpty.new()
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(state, empty)
	place(b, parent, at)
	var visual := Panel.new()
	visual.name = "Visual"
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chosen_size := at.size if visual_size == Vector2.ZERO else visual_size
	place(visual, b, Rect2((at.size - chosen_size) / 2, chosen_size))
	if texture_icon != null:
		var icon_w := minf(22, chosen_size.x - 8)
		if value != "":
			icon_w = minf(14, chosen_size.y - 8)
		var icon_x := 4.0 if value != "" else (chosen_size.x - icon_w) / 2
		picture(visual, texture_icon, Rect2(icon_x, (chosen_size.y - icon_w) / 2, icon_w, icon_w)).name = "Icon"
	var label_x := 20.0 if texture_icon != null and value != "" else 3.0
	var text := label(visual, value, Rect2(label_x, 0, chosen_size.x - label_x - 3, chosen_size.y), 11,
		INK, HORIZONTAL_ALIGNMENT_CENTER)
	text.name = "Text"
	b.tooltip_text = value
	b.accessibility_name = value
	b.button_down.connect(func() -> void: visual.modulate = Color(0.84, 0.76, 0.9, 1))
	b.button_up.connect(func() -> void: visual.modulate = Color.WHITE)
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.set_border_width_all(1)
	focus.border_color = Color("#bca5db")
	b.add_theme_stylebox_override("focus", focus)
	button_style(b, selected, action)
	return b


static func button_style(b: Button, selected: bool, action: bool, gold := false) -> void:
	var visual := b.get_node("Visual") as Panel
	var text := visual.get_node("Text") as Label
	var texture_ := GLOW if selected or (action and not b.disabled) else MODE
	var tint := Color.WHITE
	if b.disabled:
		texture_ = SILVER
		tint = Color("#99919c")
	elif gold:
		tint = Color("#f4c885")
	panel_art(visual, texture_, 8, 5.0, tint)
	text.add_theme_color_override("font_color", MUTED if b.disabled else INK)


static func button_text(b: Button, value: String, font_size: int = 11) -> void:
	var control := b.get_node("Visual/Text") as Label
	fit(control, value, font_size, MUTED if b.disabled else INK)
	b.tooltip_text = value
	b.accessibility_name = value


static func button_icon_visible(b: Button, enabled: bool) -> void:
	var visual := b.get_node("Visual") as Panel
	var icon := visual.get_node_or_null("Icon") as TextureRect
	var text := visual.get_node("Text") as Label
	if icon != null:
		icon.visible = enabled
	text.position.x = 20 if enabled else 3
	text.size.x = visual.size.x - text.position.x - 3


static func format_amount(amount: BigDecimal, round_up := false) -> String:
	## Exact decimal display only. Required amounts ceil; wallets/gains floor.
	return format_decimal(amount.serialize(), round_up) if amount != null else "—"


static func format_decimal(value: String, round_up := false) -> String:
	var parts := value.split(".")
	var integer := parts[0]
	if integer.length() <= 3:
		return value.replace(".", ",")
	var fraction := parts[1] if parts.size() > 1 else ""
	@warning_ignore("integer_division")
	var group := (integer.length() - 1) / 3
	const SUFFIX := ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No"]
	var count := integer.length() - group * 3
	if group >= SUFFIX.size():
		var exponent := integer.length() - 1
		var significant := int(integer.left(3))
		if round_up and not (integer.substr(3) + fraction).rstrip("0").is_empty():
			significant += 1
		if significant == 1000:
			significant = 100
			exponent += 1
		var digits := str(significant)
		var tail := digits.substr(1).rstrip("0")
		return digits.left(1) + ("," + tail if not tail.is_empty() else "") + "e" + str(exponent)
	var precision := count + 2
	var shown := integer.left(precision)
	if round_up and not (integer.substr(precision) + fraction).rstrip("0").is_empty():
		shown = str(int(shown) + 1)
		if shown.length() > precision:
			count += 1
			if count == 4:
				group += 1
				return "1" + SUFFIX[group] if group < SUFFIX.size() else "1e" + str(group * 3)
	var tail := shown.substr(count).rstrip("0")
	return shown.left(count) + ("," + tail if not tail.is_empty() else "") + SUFFIX[group]


static func balance_color(balance: BigDecimal, required: BigDecimal) -> Color:
	return GOLD if balance.compare(required) >= 0 else RED
