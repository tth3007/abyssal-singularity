class_name SoulUpgradeCard
extends PanelContainer

signal pressed
signal detail_requested

const HEIGHT := 80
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
var _effect_label: Label
var _effect: Label
var _price: Label
var _price_content: HBoxContainer


func _ready() -> void:
	theme_type_variation = &"ShopRow"
	custom_minimum_size.y = HEIGHT
	_build_detail_target()
	var row := UiParts.row(self, 8)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(UiParts.icon(ART.get(upgrade_id, STONES), 37))
	var body := UiParts.stack(row, 3)
	body.mouse_filter = MOUSE_FILTER_IGNORE
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	_title = UiParts.wrapped("", 17)
	_title.theme_type_variation = &"GildedHeading"
	body.add_child(_title)
	var details := UiParts.row(body, 5)
	details.mouse_filter = MOUSE_FILTER_IGNORE
	var values := UiParts.stack(details, 2)
	values.mouse_filter = MOUSE_FILTER_IGNORE
	values.size_flags_horizontal = SIZE_EXPAND_FILL
	values.alignment = BoxContainer.ALIGNMENT_CENTER
	_level = UiParts.wrapped("", 13, true)
	values.add_child(_level)
	_effect_label = UiParts.wrapped("", 12, true)
	values.add_child(_effect_label)
	_effect_label.hide()
	_effect = UiParts.wrapped("", 15)
	_effect.add_theme_color_override(&"font_color", ACCENTS.get(upgrade_id, Color("#c8a5ff")))
	values.add_child(_effect)
	_build_price(details)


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
	action.theme_type_variation = &"ProgressionAction"
	action.pressed.connect(func() -> void: pressed.emit())
	parent.add_child(action)
	_price_content = UiParts.row(action, 5)
	_price_content.mouse_filter = MOUSE_FILTER_IGNORE
	_price_content.alignment = BoxContainer.ALIGNMENT_CENTER
	_price_content.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var stone := UiParts.icon(STONES, 22)
	stone.size_flags_vertical = SIZE_SHRINK_CENTER
	_price_content.add_child(stone)
	_price = UiParts.label("", 16)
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
	_effect.text = current if upgrade.cost.is_empty() else "%s → %s" % [current, next]
	_effect_label.text = tr("shop.effect_label")
	_effect.accessibility_name = "%s · %s" % [_effect_label.text, _effect.text]
	_price.text = "—" if upgrade.cost.is_empty() else UiParts.localized_number(upgrade.cost)
	action.custom_minimum_size.x = maxf(76.0, _price_content.get_combined_minimum_size().x + 14.0)
	action.disabled = not enabled or not upgrade.allowed
	_price_content.modulate.a = 0.74 if action.disabled else 1.0
	_describe_purchase(upgrade, enabled)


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
