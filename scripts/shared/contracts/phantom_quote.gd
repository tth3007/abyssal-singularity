class_name PhantomQuote
extends ProgressionResult

var id: String
var revision: int
var cost: BigNumber
var before: BigNumber
var after: BigNumber


func matches(other: PhantomQuote) -> bool:
	return other != null and ok and other.ok and id == other.id and revision == other.revision \
		and cost != null and other.cost != null and cost.compare(other.cost) == 0 \
		and before != null and other.before != null and before.compare(other.before) == 0 \
		and after != null and other.after != null and after.compare(other.after) == 0
