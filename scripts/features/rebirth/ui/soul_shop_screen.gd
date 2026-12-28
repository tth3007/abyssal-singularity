class_name SoulShopScreen
extends VBoxContainer

signal purchase_requested(id: String)

var _heading: Label
var _wallet: Label
var _gate: Label
var _upgrades: VBoxContainer
var _rows := {}


func _ready() -> void:
	var heading := UiParts.row(self)
	heading.add_child(UiParts.icon(preload("res://assets/ui/icons/soul_shop.png"), 42))
	_heading = UiParts.wrapped("", 20)
	_heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.add_child(_heading)
	_wallet = UiParts.wrapped("", 16)
	add_child(_wallet)
	_gate = UiParts.wrapped("", 14, true)
	add_child(_gate)
	_upgrades = UiParts.stack(self)


func refresh(view: Dictionary) -> void:
	_heading.text = tr("nav.soul_shop")
	_wallet.text = tr("header.shards_format") % UiParts.number(view.economy.soul_shards)
	var unlocked: bool = view.rebirth_count > 0
	_gate.visible = not unlocked
	_gate.text = tr("shop.locked")
	_upgrades.visible = unlocked
	if not unlocked:
		return
	for upgrade: Dictionary in view.shop_actions:
		if not _rows.has(upgrade.id):
			_add_row(upgrade.id)
		_refresh_row(_rows[upgrade.id], upgrade, view.active)


func _add_row(id: String) -> void:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"CompactPanel"
	panel.name = id
	_upgrades.add_child(panel)
	var stack := UiParts.stack(panel, 4)
	var title := UiParts.wrapped("", 16)
	var effects := UiParts.wrapped("", 13, true)
	var status := UiParts.wrapped("", 13)
	var action := UiParts.button("")
	action.pressed.connect(func() -> void: purchase_requested.emit(id))
	for control: Control in [title, effects, status, action]:
		stack.add_child(control)
	_rows[id] = {"title": title, "effects": effects, "status": status, "action": action}


func _refresh_row(row: Dictionary, upgrade: Dictionary, active: bool) -> void:
	row.title.text = tr("upgrade.%s" % upgrade.id)
	var level := tr("shop.capped_level") % [upgrade.level, upgrade.cap] 		if upgrade.cap >= 0 else tr("shop.level") % upgrade.level
	var prefix := "+" if upgrade.effect == "exponent" else "×"
	var before := prefix + String.num(upgrade.before, 6)
	var after := prefix + String.num(upgrade.after, 6)
	row.effects.text = (tr("shop.current_effect_format") % [level, before]) if upgrade.cost.is_empty() 		else (tr("shop.effect_format") % [level, before, after])
	var status := "status.unavailable"
	if upgrade.maxed:
		status = "status.maxed"
	elif upgrade.allowed:
		status = "status.affordable"
	elif not upgrade.cost.is_empty():
		status = "status.insufficient_soul_shards"
	row.status.text = tr(status)
	row.action.text = tr("action.upgrade") if upgrade.cost.is_empty() else (
		tr("shop.buy_format") % [upgrade.next_level, UiParts.number(upgrade.cost)]
	)
	row.action.theme_type_variation = &"PrimaryAction"
	row.action.disabled = not active or not upgrade.allowed
