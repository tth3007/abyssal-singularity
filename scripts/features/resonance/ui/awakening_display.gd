class_name AwakeningDisplay
extends RefCounted

const FORM_ICONS := {
	"tu_linh": preload("res://assets/ui/icons/formation_tu_linh.png"),
	"luan_chuyen": preload("res://assets/ui/icons/formation_luan_chuyen.png"),
	"ngung_hon": preload("res://assets/ui/icons/formation_ngung_hon.png"),
}
const STONES := preload("res://assets/ui/concept/soul_stones.png")
const MINT := Color("#a8e8bd")
const GOLD := Color("#f9d382")
const ROW_HEIGHT := 56


static func format(key: String, values: Array) -> String:
	return TranslationServer.translate(key) % values


static func gate(ts: int) -> String:
	return format("awakening.gate", [ts])


static func form_name(id: String) -> String:
	return TranslationServer.translate("awakening.form." + id)


static func form_bonus(form: Dictionary) -> String:
	return format("awakening.bonus." + form.effect, [UiParts.coefficient_number(form.bonus, true) if form.effect == "exponent" else percent(form.bonus)])


static func percent(value: float) -> String:
	return UiParts.localized_decimal(String.num(value * 100.0, 1).trim_suffix(".0"))


static func framed(color: Color, base: StyleBox) -> StyleBox:
	var result := base.duplicate() as StyleBoxTexture
	result.modulate_color = color
	return result


static func price(button: Button, quote: AwakeningQuote, active: bool) -> void:
	button.text = UiParts.wallet_number(BigNumber.parse(str(quote.price)).serialize())
	button.icon = STONES
	button.add_theme_constant_override(&"icon_max_width", 19)
	button.disabled = not active or not quote.ok
	button.accessibility_name = format("awakening.price", [quote.price])
	button.tooltip_text = ResetPreview.error_text(quote) if not quote.ok else button.accessibility_name
