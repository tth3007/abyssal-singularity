class_name BreakthroughQuote
extends ProgressionResult

var revision: int
var ts: int
var required_ts: int
var count: int
var balance: int
var reward: int
var threshold: Dictionary
var at_boundary := false
var fraction := 0.0


func matches(other: BreakthroughQuote) -> bool:
	return ok and other.ok and revision == other.revision and count == other.count \
		and ts == other.ts and balance == other.balance and reward == other.reward
