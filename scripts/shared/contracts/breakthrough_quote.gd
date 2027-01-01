class_name BreakthroughQuote
extends ProgressionResult

var revision: int
var ts: int
var required_ts: int
var count: int
var balance: int
var reward: int
var threshold: Dictionary
var is_final := false
var converged := false
var final_stage: int
var seals: int
var seal_gift: int
var fraction := 0.0
# Talents that this Breakthrough would return because extra-cycle points expire.
var talents_lost: Array[String] = []


func matches(other: BreakthroughQuote) -> bool:
	return ok and other.ok and revision == other.revision and count == other.count \
		and ts == other.ts and balance == other.balance and reward == other.reward \
		and is_final == other.is_final and seals == other.seals and seal_gift == other.seal_gift
