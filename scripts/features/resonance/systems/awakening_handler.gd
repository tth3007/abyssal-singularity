class_name AwakeningHandler
extends RefCounted

enum Action { PAIR, FORM, RANK, SELECT, SWAP }
const CODE := ProgressionResult.Code
var _config: AwakeningConfig


class Preview extends ProgressionResult:
	var _action: Action
	var _id: String
	var _other: String
	var _revision: int
	var action: Action:
		get: return _action
	var id: String:
		get: return _id
	var other: String:
		get: return _other
	var revision: int:
		get: return _revision
	var next_rank := 0
	var price := 0
	var balance_after: BigNumber

	func matches(current: Preview) -> bool:
		return ok and current.ok and revision == current.revision and action == current.action \
			and id == current.id and other == current.other and next_rank == current.next_rank \
			and price == current.price and balance_after != null and balance_after.compare(current.balance_after) == 0


func _init(config: AwakeningConfig) -> void:
	_config = config


func preview(build: AwakeningState, balance: BigNumber, ascension: int,
		action: Action, id: String, other: String = "") -> Preview:
	var quote := Preview.new(CODE.OK)
	quote._action = action
	quote._id = id
	quote._other = other
	quote._revision = build.revision
	quote.error_code = _check(build, quote, ascension)
	if not quote.ok:
		return quote
	quote.balance_after = balance
	if quote.price > 0:
		var cost := BigNumber.parse(str(quote.price))
		if balance.compare(cost) < 0:
			quote.error_code = CODE.INSUFFICIENT_SHARDS
			return quote
		quote.balance_after = balance.sub(cost)
		if quote.balance_after == null or quote.balance_after.compare(balance) >= 0:
			quote.error_code = CODE.NUMERIC_LIMIT
	return quote


func _check(build: AwakeningState, quote: Preview, ascension: int) -> ProgressionResult.Code:
	var id := quote.id
	match quote.action:
		Action.PAIR:
			if not _config.pairs.has(id):
				return CODE.UNKNOWN_PAIR
			if build.owns_pair(_config, id):
				return CODE.ALREADY_OWNED
			quote.price = _config.pairs[id].price
			return CODE.OK if build.ts >= _config.pairs[id].ts else CODE.LOCKED
		Action.FORM:
			if not _config.forms.has(id):
				return CODE.INVALID_TARGET
			if _config.forms[id].price == 0 or id in build.purchased_forms:
				return CODE.ALREADY_OWNED
			quote.price = _config.forms[id].price
			return CODE.OK if build.ts >= _config.forms[id].ts else CODE.LOCKED
		Action.RANK:
			return _rank(build, quote, ascension)
		Action.SELECT:
			return CODE.OK if build.can_select(_config, id) else CODE.LOCKED
		Action.SWAP:
			if id == quote.other or id not in build.slots or quote.other not in build.slots:
				return CODE.INVALID_TARGET
			return CODE.OK if build.can_select(_config, build.selected) else CODE.LOCKED
	return CODE.INVALID_TARGET


func _rank(build: AwakeningState, quote: Preview, ascension: int) -> ProgressionResult.Code:
	if quote.id not in build.slots:
		return CODE.UNKNOWN_RUNE
	var rank: int = build.ranks.get(quote.id, 0)
	if rank >= _config.rank_prices.size():
		return CODE.LEVEL_CAP
	quote.next_rank = rank + 1
	quote.price = _config.rank_prices[rank]
	if build.ts < _config.rank_ts or ascension < quote.next_rank:
		return CODE.LOCKED
	return CODE.OK


# Only a freshly revalidated quote may be applied to a private staged copy.
func grant(build: AwakeningState, quote: Preview) -> void:
	match quote.action:
		Action.PAIR:
			build.purchased_pairs.append(quote.id)
		Action.FORM:
			build.purchased_forms.append(quote.id)
		Action.RANK:
			build.ranks[quote.id] = quote.next_rank
		Action.SELECT:
			build.selected = quote.id
		Action.SWAP:
			var first := build.slots.find(quote.id)
			var second := build.slots.find(quote.other)
			build.slots[first] = quote.other
			build.slots[second] = quote.id
