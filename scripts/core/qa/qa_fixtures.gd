extends RefCounted
## Build detached candidates only. Gameplay, quotes and gates use the normal runtime.

const SCENARIOS := {
	"ts1-resonance": 1, "ts3-formation": 3, "ts6-refinement": 6,
	"ts9-boundary": 9, "ts10-transcendence": 10, "ten-runes": 0,
	"convergence-ready": 10, "dark-hall-ready": 0, "dark-hall-converged": 0, "phantom-ready": 0, "phantom-all": 0,
}
# Input limits for QA, independent of the live balance.
const MAX_ASCENSION := 100
const MAX_CYCLE := 1_000_000


static func scenario(catalog: ConfigCatalog, id: String) -> GameState:
	if id in ["phantom-ready", "phantom-all"]:
		var phantom := scenario(catalog, "dark-hall-ready")
		phantom.breakthroughs = catalog.phantoms.gate("rune") if id == "phantom-ready" else catalog.phantoms.gate("talent")
		phantom.purification.energy = BigNumber.parse("20000")
		return phantom
	if id in ["dark-hall-ready", "dark-hall-converged"]:
		var hall := scenario(catalog, "convergence-ready")
		hall.breakthroughs = catalog.dark_hall.shop_gate if id == "dark-hall-ready" else catalog.breakthrough.convergence_count
		hall.dark_matter = 100
		if id == "dark-hall-converged":
			hall.secret_seals = 10
		return hall
	if id == "convergence-ready":
		var ready := scenario(catalog, "ts10-transcendence")
		ready.breakthroughs = catalog.breakthrough.convergence_count - 1
		ready.rebirth_count = ready.awakening.ts + ready.breakthroughs * catalog.breakthrough.required_ts
		ready.dark_matter = ready.breakthroughs
		ready.economy.essence = BigNumber.parse("1e64")
		return ready
	if not SCENARIOS.has(id):
		return null
	var state := GameBootstrap.create_state(catalog)
	var cycle: int = SCENARIOS[id]
	state.awakening.ts = cycle
	state.rebirth_count = cycle + 20 if cycle > 0 else 0
	state.economy.soul_shards = BigNumber.parse("100")
	var gate := catalog.cycle_gates.next(cycle, 0)
	state.economy.essence = gate.threshold
	for rune: RuneState in state.runes.values():
		rune.unlocked = true
		if cycle == 9:
			rune.ascension = maxi(gate.all_ascended, gate.subset_ascended)
		elif cycle >= catalog.awakening.rank_ts:
			rune.ascension = 2
		if cycle >= catalog.talents.unlock_ts or cycle == 9:
			rune.mastery = catalog.mastery_milestones()[0].threshold
	return state


static func _count(text: String, maximum: int) -> int:
	if text.length() > 15 or not text.is_valid_int() or text.begins_with("-"):
		return -1
	var value := text.to_int()
	return value if value <= maximum else -1


static func edit(catalog: ConfigCatalog, state: GameState, field: String, value: String,
		id: String = "", ascension: String = "") -> GameState:
	var staged := state.progression_copy()
	match field:
		"essence":
			var amount := BigNumber.parse(value) if value.length() <= 48 else null
			if amount == null or amount.compare(BigNumber.parse("1e10000")) > 0 \
					or (amount.compare(BigNumber.new()) > 0 and amount.compare(BigNumber.parse("1e-10000")) < 0):
				return null
			staged.economy.essence = amount
		"soul_shards":
			var amount := _count(value, 999_999_999_999)
			if amount < 0:
				return null
			staged.economy.soul_shards = BigNumber.parse(str(amount))
		"cycle":
			var ts := _count(value, MAX_CYCLE)
			if ts < 0:
				return null
			staged.awakening.ts = ts
			var prior_cycles := mini(staged.breakthroughs, catalog.breakthrough.convergence_count - 1) \
				* catalog.breakthrough.required_ts
			staged.rebirth_count = maxi(prior_cycles + ts, staged.rebirth_count)
			# Reject downgrades that invalidate purchased rights or allocations.
			var codec := SaveCodec.new(catalog, GameBootstrap.create_pricing(catalog))
			if codec.decode(codec.encode(staged, 0, 0.0)).state == null:
				return null
		"unlock", "rune":
			if field == "rune" and id != "all" and not state.runes.has(id):
				return null
			var rank := _count(ascension, MAX_ASCENSION)
			var level := _count(value, GameBootstrap.create_pricing(catalog).level_cap(rank))
			if field == "rune" and (rank < 0 or level < 1):
				return null
			for key: String in state.runes:
				if field == "rune" and key != id and id != "all":
					continue
				var source := state.runes[key]
				if field == "unlock" and source.unlocked:
					continue
				# simulation_copy shares RuneState objects. Replace, never modify one in place.
				var next := source.reset_progress(true, rank if field == "rune" else 0)
				if field == "rune":
					next.level = level
				staged.runes[key] = next
		_:
			return null
	return staged
