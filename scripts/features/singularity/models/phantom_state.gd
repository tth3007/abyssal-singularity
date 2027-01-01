class_name PhantomState
extends RefCounted

const SHOP_PRIORITIES := ["multiplier", "exponent", "speed", "ascension_gain", "pairs", "forms"]
const TALENT_PRIORITIES := ["destruction", "chronomancer", "necromancer", "architect"]
var owned: Array[String] = []
var enabled: Array[String] = []
var cooldowns: Dictionary[String, int] = {}
var minimum_reward := BigNumber.new()
var shop_priority := "multiplier"
var talent_priority := "destruction"
var warning := true
var pending_rebirth := false


func copy() -> PhantomState:
	var next := PhantomState.new()
	next.owned = owned.duplicate()
	next.enabled = enabled.duplicate()
	next.cooldowns = cooldowns.duplicate()
	next.minimum_reward = minimum_reward
	next.shop_priority = shop_priority
	next.talent_priority = talent_priority
	next.warning = warning
	next.pending_rebirth = pending_rebirth
	return next


func snapshot() -> Dictionary:
	return {"owned": owned.duplicate(), "enabled": enabled.duplicate(), "cooldowns": cooldowns.duplicate(),
		"minimum_reward": minimum_reward.serialize(), "shop_priority": shop_priority,
		"talent_priority": talent_priority, "warning": warning, "pending_rebirth": pending_rebirth}


func advance_cooldowns() -> void:
	for id: String in cooldowns.keys():
		cooldowns[id] -= 1
		if cooldowns[id] <= 0:
			cooldowns.erase(id)


func ready(id: String) -> bool:
	return id in enabled and not cooldowns.has(id)
