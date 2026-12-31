class_name PurificationQuote
extends ProgressionResult

var tier_id: String
var bought: int
var cost: int
var revision: int
var balance: int


func matches(other: PurificationQuote) -> bool:
	return other != null and other.ok and ok and tier_id == other.tier_id \
		and bought == other.bought and cost == other.cost and revision == other.revision \
		and balance == other.balance
