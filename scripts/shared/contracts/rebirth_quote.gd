class_name RebirthQuote
extends ProgressionResult

var reward: BigNumber
var balance_after: BigNumber
var base_reward := 0
var band_factor := 1.0
# Reward bands in ascending order: {"factor", "essence", "reached"}. Filled even while the gate is closed.
var bands: Array[Dictionary] = []
var revision := -1
var cycle := -1
var requirements: Array[Dictionary] = []

func matches(current: RebirthQuote) -> bool:
	return ok and current.ok and revision == current.revision and cycle == current.cycle \
		and reward != null and reward.compare(current.reward) == 0 and balance_after != null \
		and balance_after.compare(current.balance_after) == 0
