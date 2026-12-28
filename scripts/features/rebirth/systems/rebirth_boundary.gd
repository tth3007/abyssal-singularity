class_name RebirthBoundary
extends RefCounted

# Only the short decimal powers used to decide a representable integer
# reward need exact products. Decimal shifts stay separate from the limbs.
const MAX_POWER := 32
const INTEGER_LIMIT := 1_000_000_000_000_000
const RADIX := 1_000_000_000
const WIDTH := 9

var _left: String
var _right_factor: PackedInt64Array
var _shift: int
var _denominator: int


func _init(
		essence: Dictionary, threshold: Dictionary, numerator: int, denominator: int,
		factor: Dictionary = {"m": "1", "e": "0"}
) -> void:
	var amount := String(essence.m).replace(".", "")
	var gate := String(threshold.m).replace(".", "")
	var reward_digits := String(factor.m).replace(".", "")
	_left = _digits(_multiply(_power(amount.to_int(), numerator), _power(reward_digits.to_int(), denominator)))
	_right_factor = _power(gate.to_int(), numerator)
	_shift = (int(essence.e) - int(threshold.e) + gate.length() - amount.length()) * numerator
	_shift += (int(factor.e) - reward_digits.length() + 1) * denominator
	_denominator = denominator


func floor_reward(estimate: BigNumber) -> BigNumber:
	# The estimate only seeds the search. Both sides of the floor are
	# certified against the saved decimals, even at exact powers.
	var saved := estimate.serialize()
	var places := clampi(int(saved.e) + 1, 1, 16)
	var digits := String(saved.m).replace(".", "").rpad(places, "0")
	var candidate := clampi(digits.left(places).to_int(), 1, INTEGER_LIMIT)
	var low := 1
	var high := INTEGER_LIMIT
	if _reaches(candidate):
		if candidate == INTEGER_LIMIT:
			return estimate.floor_approx()
		if not _reaches(candidate + 1):
			return BigNumber.parse(str(candidate))
		low = candidate + 1
	else:
		high = candidate - 1
	while low < high:
		@warning_ignore("integer_division")
		var middle := (low + high + 1) / 2
		if _reaches(middle):
			low = middle
		else:
			high = middle - 1
	return BigNumber.parse(str(low))


func _reaches(reward: int) -> bool:
	# E^p * factor^q >= threshold^p * reward^q for the reduced exponent p/q.
	var right := _digits(_multiply(_right_factor, _power(reward, _denominator)))
	var length := _left.length() + _shift
	if length != right.length():
		return length > right.length()
	var width := maxi(_left.length(), right.length())
	return _left.rpad(width, "0") >= right.rpad(width, "0")


static func _power(value: int, exponent: int) -> PackedInt64Array:
	var base := PackedInt64Array()
	while value > 0:
		base.append(value % RADIX)
		@warning_ignore("integer_division")
		value /= RADIX
	var result := PackedInt64Array([1])
	while exponent > 0:
		if exponent & 1:
			result = _multiply(result, base)
		exponent >>= 1
		if exponent > 0:
			base = _multiply(base, base)
	return result


static func _multiply(a: PackedInt64Array, b: PackedInt64Array) -> PackedInt64Array:
	var product := PackedInt64Array()
	product.resize(a.size() + b.size())
	for i: int in a.size():
		var carry := 0
		for j: int in b.size():
			# Each term including carry is below RADIX^2, safely within int64.
			var term := product[i + j] + a[i] * b[j] + carry
			product[i + j] = term % RADIX
			@warning_ignore("integer_division")
			carry = term / RADIX
		product[i + b.size()] = carry
	if product[-1] == 0:
		product.resize(product.size() - 1)
	return product


static func _digits(limbs: PackedInt64Array) -> String:
	var digits := str(limbs[-1])
	for i: int in range(limbs.size() - 2, -1, -1):
		digits += str(limbs[i]).lpad(WIDTH, "0")
	return digits
