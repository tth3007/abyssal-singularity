class_name BigNumber
extends RefCounted

## Nonnegative decimal floating point. Operations return new values, or null
## for invalid inputs/range errors. log10(0) returns -INF.
const MAX_EXP := 9223372036854775807
const MIN_EXP := -MAX_EXP - 1
const ALIGN_LIMIT := 16
const EXACT_FLOAT_LIMIT := 9007199254740992.0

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


static func deserialize(data: Dictionary) -> BigNumber:
	if not data.get("m") is String or not data.get("e") is String:
		return null
	if "e" in String(data.m).to_lower():
		return null
	return parse(data.m + "e" + data.e)


func serialize() -> Dictionary:
	if _m == 0:
		return {"m": "0", "e": "0"}
	return {"m": String.num(_m, 16), "e": str(_e)}


func format() -> String:
	return "%se%d" % [String.num(_m, 16), _e]


func compare(other: BigNumber) -> int:
	if _m == 0 or other._m == 0 or _e == other._e:
		return 1 if _m > other._m else (-1 if _m < other._m else 0)
	return 1 if _e > other._e else -1


func _aligned(other: BigNumber) -> float:
	if other._m == 0 or (_e >= MIN_EXP + ALIGN_LIMIT and other._e < _e - ALIGN_LIMIT):
		return 0.0
	return other._m * (10.0 ** (other._e - _e))


func add(other: BigNumber) -> BigNumber:
	if other == null:
		return null
	if compare(other) < 0:
		return other.add(self)
	return _normalize(_m + _aligned(other), _e)


func sub(other: BigNumber) -> BigNumber:
	if other == null or compare(other) < 0:
		return null
	return _normalize(_m - _aligned(other), _e)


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


func log10() -> float:
	return float(_e) + log(_m) / log(10.0) if _m > 0 else -INF


## Real powers use logarithms. Reject exponents beyond binary64 unit resolution.
func pow(exponent: float) -> BigNumber:
	if not is_finite(exponent):
		return null
	if exponent == 0:
		return _value(1, 0)
	if exponent == 1:
		return _value(_m, _e)
	if _m == 0:
		return _value(0, 0) if exponent > 0 else null
	var magnitude := log10() * exponent
	if absf(float(_e)) >= EXACT_FLOAT_LIMIT or absf(magnitude) >= EXACT_FLOAT_LIMIT:
		return null
	var whole := floori(magnitude)
	return _normalize(10.0 ** (magnitude - whole), whole)


func floor_approx() -> BigNumber:
	if _e < 0:
		return _value(0, 0)
	if _e >= ALIGN_LIMIT:
		return _value(_m, _e)
	var scale := 10.0 ** _e
	return _normalize(floorf(_m * scale) / scale, _e)
