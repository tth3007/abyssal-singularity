class_name GameRunePurchases
extends RefCounted


static func unlock_allowed(id: String, order: PackedStringArray, runes: Dictionary[String, RuneState]) -> bool:
	var index := order.find(id)
	return index == 0 or (index > 0 and runes[order[index - 1]].unlocked)


static func unlock(config: RuneConfig, order: PackedStringArray, runes: Dictionary[String, RuneState],
		wallet: EconomyState) -> PurchaseResult:
	if config == null:
		return PurchaseResult.unknown_rune()
	var rune := runes[config.id]
	if rune.unlocked:
		return PurchaseResult.new(PurchaseResult.Code.ALREADY_UNLOCKED)
	if not unlock_allowed(config.id, order, runes):
		return PurchaseResult.new(PurchaseResult.Code.LOCKED)
	if not wallet.spend_essence(config.unlock_cost):
		return PurchaseResult.new(PurchaseResult.Code.INSUFFICIENT_ESSENCE)
	rune.unlocked = true
	return PurchaseResult.new(PurchaseResult.Code.OK)


static func buy(state: GameState, config: RuneConfig, mode: String,
		purchases: RunePurchaseHandler, factor: float) -> PurchaseResult:
	if config == null:
		return PurchaseResult.unknown_rune()
	var rune := state.runes[config.id]
	var wallet := state.economy
	if not rune.unlocked:
		return PurchaseResult.new(PurchaseResult.Code.LOCKED)
	var quote := purchases.quote_levels(mode, rune.level, rune.ascension, config.base_upgrade_cost, wallet.essence, factor)
	if not quote.result.ok:
		return quote.result
	if not wallet.spend_essence(quote.cost):
		return PurchaseResult.new(PurchaseResult.Code.NUMERIC_LIMIT)
	rune.level += quote.result.levels_bought
	return quote.result
