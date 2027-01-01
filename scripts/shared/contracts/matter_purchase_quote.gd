class_name MatterPurchaseQuote
extends ProgressionResult

var item_id: String
var level: int
var cost: int
var revision: int
var balance: int


func matches(other: MatterPurchaseQuote) -> bool:
	return other != null and other.get_script() == get_script() and other.ok and ok \
		and item_id == other.item_id and level == other.level and cost == other.cost \
		and revision == other.revision and balance == other.balance
