class_name BigNumber
extends RefCounted

## Nonnegative decimal floating point. Operations return new values, or null
## for invalid inputs/range errors. log10(0) returns -INF.
const MAX_EXP := 9223372036854775807
const MIN_EXP := -MAX_EXP - 1
const ALIGN_LIMIT := 16
const EXACT_FLOAT_LIMIT := 9007199254740992.0
const _SIGNIFICANT_DIGITS := 15

var _m: float = 0.0
var _e: int = 0


static func _fits_sum(a: int, b: int) -> bool:
	if b > 0:
		return a <= MAX_EXP - b
	if b < 0:
		return a >= MIN_EXP - b
	return true


static func _value(m: float, e: int) -> BigNumber:
	var result := BigNumber.new()
	if m != 0.0:
		result._m = m
		result._e = e
	return result


static func _normalize(m: float, e: int) -> BigNumber:
	if m == 0.0:
		return _value(0, 0)
	while m < 1.0:
		if e == MIN_EXP:
			return null
		m *= 10.0
		e -= 1
	if m >= 10.0:
		if e == MAX_EXP:
			return null
		m /= 10.0
		e += 1
	return _value(m, e)


static func _unsigned_digits(s: String) -> bool:
	if s.is_empty():
		return false
	for i: int in s.length():
		var digit := s.unicode_at(i)
		if digit < 48 or digit > 57:
			return false
	return true


static func _valid_exp(s: String) -> bool:
	var digits := s.substr(1) if s.begins_with("-") or s.begins_with("+") else s
	if not _unsigned_digits(digits):
		return false
	digits = digits.lstrip("0")
	var limit := "9223372036854775808" if s.begins_with("-") else "9223372036854775807"
	return digits.length() < 19 or (digits.length() == 19 and digits <= limit)


static func parse(text: String) -> BigNumber:
	var parts := text.to_lower().split("e")
	if parts.size() > 2:
		return null
	var exp_text := parts[1] if parts.size() == 2 else "0"
	if not _valid_exp(exp_text):
		return null
	var e := exp_text.to_int()
	var decimal := parts[0].trim_prefix("+").split(".")
	if decimal.size() > 2:
		return null
	var digits := "".join(decimal)
	if not _unsigned_digits(digits):
		return null
	var significant := digits.lstrip("0")
	if significant.is_empty():
		return _value(0, 0)
	var shift := decimal[0].length() - (digits.length() - significant.length()) - 1
	if not _fits_sum(e, shift):
		return null
	var m := (significant.left(1) + "." + significant.substr(1, 17)).to_float()
	return _normalize(m, e + shift)


# Use the entire binary64 factor (e.g. 1/15 cycles/s), without str() truncation.
static func from_factor(value: float) -> BigNumber:
	if not is_finite(value) or value < 0.0:
		return null
	var exponent := 0
	while value >= 10.0:
		value /= 10.0
		exponent += 1
	return _normalize(value, exponent)


static func deserialize(data: Dictionary) -> BigNumber:
	if not data.get("m") is String or not data.get("e") is String:
		return null
	if "e" in String(data.m).to_lower():
		return null
	return parse(data.m + "e" + data.e)


func serialize() -> Dictionary:
	if _m == 0:
		return {"m": "0", "e": "0"}
	return {"m": _saved_mantissa(), "e": str(_e)}


func _saved_mantissa() -> String:
	# One leading digit plus 14 decimals survives Godot's decimal parser.
	var mantissa := String.num(_m, _SIGNIFICANT_DIGITS - 1)
	if mantissa == "10.0":
		# Keep the normalized exponent even at MAX_EXP.
		mantissa = String.num(_m, _SIGNIFICANT_DIGITS)
	return mantissa


# Compare and debit the same decimal digits as the wallet snapshot. Reserve
# one extra place for the near-10 case without rounding across an exponent.
func _wallet_units() -> int:
	return _saved_mantissa().replace(".", "").rpad(_SIGNIFICANT_DIGITS + 1, "0").to_int()


func format() -> String:
	return "%se%d" % [String.num(_m, 16), _e]


func compare(other: BigNumber) -> int:
	if _m == 0 or other._m == 0:
		return 1 if _m > other._m else (-1 if _m < other._m else 0)
	if _e != other._e:
		return 1 if _e > other._e else -1
	return signi(_wallet_units() - other._wallet_units())


func _alignment_factor(other: BigNumber) -> float:
	if other._m == 0 or (_e >= MIN_EXP + ALIGN_LIMIT and other._e < _e - ALIGN_LIMIT):
		return 0.0
	return 10.0 ** (other._e - _e)


func add(other: BigNumber) -> BigNumber:
	if other == null:
		return null
	# Keep guard digits for intermediate sums and products.
	if other._m > 0 and (_m == 0 or _e < other._e):
		return other.add(self)
	# Repeated integer increments (mastery) must not drift between saves.
	# Recover only exact small integers, never round a fractional operand.
	if _e < _SIGNIFICANT_DIGITS and other._e >= 0 and other._m > 0:
		var scale := 10.0 ** _e
		var other_scale := 10.0 ** other._e
		var a := roundf(_m * scale)
		var b := roundf(other._m * other_scale)
		if a / scale == _m and b / other_scale == other._m:
			return _normalize((a + b) / scale, _e)
	return _normalize(_m + other._m * _alignment_factor(other), _e)


func sub(other: BigNumber) -> BigNumber:
	if other == null or compare(other) < 0:
		return null
	if other._m == 0:
		return _value(_m, _e)
	# Only adjacent or equal exponents risk catastrophic cancellation.
	# Align those decimal digits exactly in int64 before converting back.
	if _e == other._e or (_e > MIN_EXP and _e - 1 == other._e):
		var scale := 1 if _e == other._e else 10
		var remaining := _wallet_units() * scale - other._wallet_units()
		if remaining == 0:
			return _value(0, 0)
		# Normalize once. Repeated float shifts can put an exact power
		# of ten just below its correct exponent after cancellation.
		var places := str(remaining).length() - 1
		var shift := places - _SIGNIFICANT_DIGITS - (1 if scale == 10 else 0)
		if not _fits_sum(_e, shift):
			return null
		return _normalize(float(remaining) / (10.0 ** places), _e + shift)
	var cost := other._saved_mantissa().to_float() * _alignment_factor(other)
	return _normalize(_saved_mantissa().to_float() - cost, _e)


func mul(other: BigNumber) -> BigNumber:
	if other == null:
		return null
	if _m == 0 or other._m == 0:
		return _value(0, 0)
	var m := _m * other._m
	var a := _e
	var b := other._e
	if m >= 10:
		m /= 10
		if a < MAX_EXP:
			a += 1
		elif b < MAX_EXP:
			b += 1
		else:
			return null
	return _value(m, a + b) if _fits_sum(a, b) else null


func div(other: BigNumber) -> BigNumber:
	if other == null or other._m == 0:
		return null
	if _m == 0:
		return _value(0, 0)
	var m := _m / other._m
	var a := _e
	var b := other._e
	if m < 1:
		m *= 10
		if a > MIN_EXP:
			a -= 1
		elif b < MAX_EXP:
			b += 1
		else:
			return null
	if (b > 0 and a < MIN_EXP + b) or (b < 0 and a > MAX_EXP + b):
		return null
	return _normalize(m, a - b)


# Exact floor(log10) for positive numbers, even beyond float unit resolution.
func decimal_exponent() -> int:
	return _e


func log10() -> float:
	return float(_e) + log(_m) / log(10.0) if _m > 0 else -INF


## A float power must distinguish adjacent integers. Only fractional powers
## also require unit resolution in the base and result decimal exponents.
func pow(exponent: float) -> BigNumber:
	if not is_finite(exponent) or absf(exponent) >= EXACT_FLOAT_LIMIT:
		return null
	if exponent == 0:
		return _value(1, 0)
	if exponent == 1:
		return _value(_m, _e)
	if _m == 0:
		return _value(0, 0) if exponent > 0 else null
	var integer := int(exponent)
	var fraction := exponent - integer
	if fraction == 0.0:
		return _pow_integer(integer)
	# The combined logarithm is suitable only for the range check.
	if absf(float(_e)) >= EXACT_FLOAT_LIMIT or absf(log10() * exponent) >= EXACT_FLOAT_LIMIT:
		return null
	var integral_power := _pow_integer(integer)
	if integral_power == null:
		return null
	return integral_power.mul(_pow_fraction(fraction))


func _pow_integer(exponent: int) -> BigNumber:
	var result := _value(1, 0)
	var factor := result.div(self) if exponent < 0 else self
	var remaining := absi(exponent)
	while remaining > 0:
		if factor == null:
			return null
		if remaining & 1:
			result = result.mul(factor)
			if result == null:
				return null
		remaining >>= 1
		if remaining > 0:
			factor = factor.mul(factor)
	return result


# Dekker's binary64 split (2^27 + 1) recovers the rounding error in a*b.
# At large decimal exponents that error can be most of the fractional part.
static func _product_error(a: float, b: float, product: float) -> float:
	const SPLITTER := 134217729.0
	var scaled_a := a * SPLITTER
	var scaled_b := b * SPLITTER
	var high_a := scaled_a - (scaled_a - a)
	var high_b := scaled_b - (scaled_b - b)
	var low_a := a - high_a
	var low_b := b - high_b
	return ((high_a * high_b - product + low_a * high_b) + high_a * low_b) + low_a * low_b


func _pow_fraction(fraction: float) -> BigNumber:
	# Keep the small mantissa logarithm separate from the integer shift.
	var shift := float(_e) * fraction
	var whole := int(shift)
	var remainder := (shift - whole) + _product_error(float(_e), fraction, shift)
	var mantissa_log := log(_m) / log(10.0) * fraction
	return _normalize(10.0 ** (remainder + mantissa_log), whole)


func ceil_approx() -> BigNumber:
	if _m == 0.0:
		return _value(0, 0)
	if _e < 0:
		return _value(1, 0)
	if _e >= _SIGNIFICANT_DIGITS:
		return _value(_m, _e)
	# Use the same decimal precision as compare(), sub() and saved wallets.
	var units := _wallet_units()
	var places := int(10.0 ** (_SIGNIFICANT_DIGITS - _e))
	@warning_ignore("integer_division")
	var integer := units / places
	return parse(str(integer + int(units % places != 0)))


func floor_approx() -> BigNumber:
	if _e < 0:
		return _value(0, 0)
	if _e >= ALIGN_LIMIT:
		return _value(_m, _e)
	var scale := 10.0 ** _e
	# Compare in the original units. Scaling an integer can round just below it.
	var candidate := roundf(_m * scale)
	if candidate >= EXACT_FLOAT_LIMIT:
		return _value(_m, _e)
	if candidate / scale > _m:
		candidate -= 1.0
	return _value(candidate / scale, _e)
