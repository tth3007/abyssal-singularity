class_name AwakeningQuote
extends ProgressionResult

enum Action { PAIR, FORM, RANK, SELECT, SWAP }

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

func matches(current: AwakeningQuote) -> bool:
	return ok and current.ok and revision == current.revision and action == current.action \
		and id == current.id and other == current.other and next_rank == current.next_rank \
		and price == current.price and balance_after != null and balance_after.compare(current.balance_after) == 0
