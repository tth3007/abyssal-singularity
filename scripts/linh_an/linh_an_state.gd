class_name LinhAnState
extends RefCounted

# In header order: three rows, three columns and the two diagonals.
const LINES := [
	["kim", "moc", "thuy"], ["hoa", "tho", "nhat"], ["nguyet", "tinh", "thoi_khong"],
	["kim", "hoa", "nguyet"], ["moc", "tho", "tinh"], ["thuy", "nhat", "thoi_khong"],
	["kim", "tho", "thoi_khong"], ["thuy", "tho", "nguyet"]
]
const MAX_ASCENSIONS := 10
const FIRST_CAP := 50
const CAP_STEP := 25
const BUY_MAX := -1
const BUY_MODES := [1, 10, 100, BUY_MAX]
const PERCENTS := [25, 50, 100]


class Sigil extends RefCounted:
	var id: String
	var level := 0 # Locked until level 1.
	var ascensions := 0
	var phase_units := 0
	var claimed := 0
	var stones := BigDecimal.new()

	func cap() -> int:
		return FIRST_CAP + CAP_STEP * ascensions

	func output() -> int:
		@warning_ignore("integer_division")
		return level << (level / 25)

	# Only production uses Qt. Ascension and exchange reserves still use Q.
	func production(bonus_percent: int) -> int:
		@warning_ignore("integer_division")
		return output() * (100 + bonus_percent) / 100

	func at_ascension() -> bool:
		return level == cap() and ascensions < MAX_ASCENSIONS

	func ascension_stones() -> BigDecimal:
		return BigDecimal.parse(str(10 * output()))


var sigils: Dictionary[String, Sigil] = {}
var essence: BigDecimal
var percent := 50
var keep := true
var buy_mode := 1
var broken_seals := 0
var focused_id: String


func _init(config: LinhAnConfig) -> void:
	focused_id = config.initial_sigil
	essence = config.initial_essence
	for definition in config.sigils:
		var row := Sigil.new()
		row.id = definition.id
		if row.id == config.initial_sigil:
			row.level = 1
		sigils[row.id] = row


func line_tier(line: Array, config: LinhAnConfig) -> int:
	var lowest := mini(sigils[line[0]].level, mini(sigils[line[1]].level, sigils[line[2]].level))
	var tier := 0
	for threshold in config.line_levels:
		if lowest < threshold:
			break
		tier += 1
	return tier


func total_tiers(config: LinhAnConfig) -> int:
	var total := 0
	for line: Array in LINES:
		total += line_tier(line, config)
	return total


func production_bonus(config: LinhAnConfig) -> int:
	return total_tiers(config) * config.bonus_percent_per_tier


func units_per_ms(id: String, config: LinhAnConfig) -> int:
	return config.focus_units_per_ms if id == focused_id else SigilDefinition.UNITS_PER_MS


## Check the whole player state before any debit or production, including locked rows.
func is_valid(config: LinhAnConfig) -> bool:
	if essence == null or percent not in PERCENTS or buy_mode not in BUY_MODES \
			or sigils.size() != config.sigils.size():
		return false
	var focused: Sigil = sigils.get(focused_id)
	if focused == null or focused.level <= 0:
		return false
	var amount := essence.serialize()
	if amount.contains(".") and not amount.ends_with(".5"):
		return false
	if broken_seals < 0 or broken_seals >= config.sigils[0].seal_costs.size():
		return false
	var locked := false
	for definition in config.sigils:
		var row: Sigil = sigils.get(definition.id)
		if row == null or row.id != definition.id or row.stones == null:
			return false
		if row.ascensions < 0 or row.ascensions > MAX_ASCENSIONS:
			return false
		# Valid levels/ascensions imply earlier milestones if the last claimed one is met.
		if row.claimed < 0 or row.claimed > config.milestones.size() \
				or (row.claimed > 0 and not config.milestones[row.claimed - 1].reached(
					row.level, row.ascensions)):
			return false
		if row.level == 0:
			locked = true
			if row.id == config.initial_sigil or row.ascensions != 0 or row.phase_units != 0 \
					or row.stones.serialize() != "0":
				return false
			continue
		if locked or row.level < 1 or row.level > row.cap():
			return false
		if row.ascensions > 0 and row.level < row.cap() - CAP_STEP:
			return false
		if row.phase_units < 0 or row.phase_units >= definition.cycle_units() \
				or row.stones.serialize().contains("."):
			return false
	return locked or broken_seals == 0


## Detached snapshot for staging transactions and for readers outside the session.
func snapshot(config: LinhAnConfig) -> LinhAnState:
	if not is_valid(config):
		return null
	var copy := LinhAnState.new(config)
	copy.essence = BigDecimal.parse(essence.serialize())
	copy.focused_id = focused_id
	copy.percent = percent
	copy.keep = keep
	copy.buy_mode = buy_mode
	copy.broken_seals = broken_seals
	for id in sigils:
		var source := sigils[id]
		var target := copy.sigils[id]
		target.level = source.level
		target.claimed = source.claimed
		target.ascensions = source.ascensions
		target.phase_units = source.phase_units
		target.stones = BigDecimal.parse(source.stones.serialize())
	return copy
