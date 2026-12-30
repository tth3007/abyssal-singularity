class_name SoulUpgradeCard
extends PanelContainer

signal pressed
signal detail_requested

const HEIGHT := 78
const PRICE_WIDTH := 72
const ART := {
	"multiplier": preload("res://assets/ui/icons/stat_multiplier.png"),
	"exponent": preload("res://assets/ui/icons/stat_exponent.png"),
	"speed": preload("res://assets/ui/icons/stat_speed.png"),
	"ascension_gain": preload("res://assets/ui/icons/ascension.png"),
}
const ACCENTS := {
	"multiplier": Color("#c8a5ff"),
	"exponent": Color("#f4d78e"),
	"speed": Color("#94dbff"),
	"ascension_gain": Color("#deb2f5"),
}
const STONES := preload("res://assets/ui/concept/soul_stones.png")

var upgrade_id: String
var action: Button
var detail: Button
var _title: Label
var _level: Label
var _heading: HBoxContainer
var _effect: Label
var _price: Label
var _price_content: HBoxContainer


func _ready() -> void:
	theme_type_variation = &"ShopRow"
	custom_minimum_size.y = HEIGHT
	_build_detail_target()
	var row := UiParts.row(self, 6)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	var artwork := UiParts.icon(ART.get(upgrade_id, STONES), 30)
	artwork.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(artwork)
	var body := UiParts.stack(row, 1)
	body.mouse_filter = MOUSE_FILTER_IGNORE
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	body.size_flags_vertical = SIZE_SHRINK_CENTER
	_heading = UiParts.row(body, 5)
	_heading.mouse_filter = MOUSE_FILTER_IGNORE
	_heading.custom_minimum_size.y = 22
	_title = UiParts.label("", 14)
	_title.theme_type_variation = &"GildedHeading"
	_level = UiParts.label("", 11, true)
	for caption: Label in [_title, _level]:
		caption.clip_text = true
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_heading.add_child(caption)
	_heading.resized.connect(_fit_heading)
	_effect = UiParts.label("", 12)
	_effect.clip_text = true
	_effect.add_theme_color_override(&"font_color", ACCENTS.get(upgrade_id, Color("#c8a5ff")))
	_effect.resized.connect(func() -> void: UiParts.fit_text(_effect, _effect.text, 12))
	body.add_child(_effect)
	_build_price(row)


func _build_detail_target() -> void:
	detail = UiParts.button("")
	detail.name = "OpenDetail"
	detail.theme_type_variation = &"ProgressionAction"
	var transparent := StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed"]:
		detail.add_theme_stylebox_override(state, transparent)
	detail.pressed.connect(func() -> void: detail_requested.emit())
	add_child(detail)


func _build_price(parent: HBoxContainer) -> void:
	action = UiParts.button("")
	action.name = "Purchase"
	action.theme_type_variation = &"ShopPrice"
	action.custom_minimum_size.x = PRICE_WIDTH
	action.size_flags_vertical = SIZE_SHRINK_CENTER
	action.pressed.connect(func() -> void: pressed.emit())
	parent.add_child(action)
	_price_content = UiParts.row(action, 3)
	_price_content.mouse_filter = MOUSE_FILTER_IGNORE
	_price_content.alignment = BoxContainer.ALIGNMENT_CENTER
	_price_content.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var stone := UiParts.icon(STONES, 16)
	stone.size_flags_vertical = SIZE_SHRINK_CENTER
	_price_content.add_child(stone)
	_price = UiParts.label("", 12)
	_price.clip_text = true
	_price.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_price.mouse_filter = MOUSE_FILTER_IGNORE
	_price_content.add_child(_price)


func refresh(upgrade: Dictionary, enabled: bool) -> void:
	_title.text = tr("upgrade.%s" % upgrade_id)
	detail.accessibility_name = tr("comparison.shop_title") % _title.text
	_level.text = tr("shop.capped_level") % [upgrade.level, upgrade.cap] if upgrade.cap >= 0 \
		else tr("shop.level") % upgrade.level
	var prefix := "+" if upgrade.effect == "exponent" else "×"
	var current := prefix + UiParts.localized_decimal(String.num(upgrade.before, 6))
	var next := prefix + UiParts.localized_decimal(String.num(upgrade.after, 6))
	_fit_heading()
	UiParts.fit_text(_effect, current if upgrade.cost.is_empty() else "%s → %s" % [current, next], 12)
	_effect.accessibility_name = "%s · %s" % [tr("shop.effect_label"), _effect.text]
	_price.text = "—" if upgrade.cost.is_empty() else UiParts.localized_number(upgrade.cost)
	var minimum_price_width := UiParts.text_width(_price, 9) + 27.0
	action.custom_minimum_size.x = maxf(PRICE_WIDTH, minimum_price_width)
	UiParts.fit_inline([_price], [12], action.custom_minimum_size.x - 27.0)
	action.disabled = not enabled or not upgrade.allowed
	_price_content.modulate.a = 0.74 if action.disabled else 1.0
	_describe_purchase(upgrade, enabled)


func _fit_heading() -> void:
	UiParts.fit_inline([_title, _level], [14, 11], _heading.size.x - _heading.get_theme_constant(&"separation"))


func _describe_purchase(upgrade: Dictionary, enabled: bool) -> void:
	var status := "status.unavailable"
	if upgrade.maxed:
		status = "status.maxed"
	elif not upgrade.allowed and not upgrade.cost.is_empty():
		status = "status.insufficient_soul_shards"
	action.accessibility_name = "%s · %s" % [tr("action.upgrade"), _title.text]
	var details := PackedStringArray([_level.text, _effect.accessibility_name])
	if not upgrade.cost.is_empty():
		details.append("%s %s" % [_price.text, tr("currency.soul_shards")])
	if not upgrade.allowed or not enabled:
		details.append(tr(status))
	action.accessibility_description = " · ".join(details)
	action.tooltip_text = action.accessibility_description
