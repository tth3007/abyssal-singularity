class_name BigDecimal
extends RefCounted

## Exact, nonnegative finite decimals. Operations return new values.
## Little-endian base 10. The lowest _scale digits follow the decimal point.
var _digits := PackedByteArray([0])
var _scale := 0


## Accept canonical ASCII only. Never parse a JSON number via float.
static func parse(encoded: Variant) -> BigDecimal:
	if not encoded is String:
		return null
	var value: String = encoded
	var point := value.find(".")
	if value.is_empty() or point == 0 or point == value.length() - 1:
		return null
	if value.begins_with("0") and value.length() > 1 and point != 1:
		return null
	if point >= 0 and value.ends_with("0"):
		return null
	var digits := PackedByteArray()
	for i in range(value.length() - 1, -1, -1):
		if i == point:
			continue
		var digit := value.unicode_at(i) - 48
		if digit < 0 or digit > 9:
			return null
		digits.append(digit)
	var scale := value.length() - point - 1 if point >= 0 else 0
	return _normalized(digits, scale)


func serialize() -> String:
	var bytes := PackedByteArray()
	for i in range(_digits.size() - 1, -1, -1):
		if i == _scale - 1:
			bytes.append(46) # Decimal point.
		bytes.append(_digits[i] + 48)
	return bytes.get_string_from_ascii()


func compare(other: BigDecimal) -> int:
	var width := _digits.size() - _scale
	var other_width := other._digits.size() - other._scale
	if width != other_width:
		return signi(width - other_width)
	for place in range(width - 1, -maxi(_scale, other._scale) - 1, -1):
		var difference := _digit(place) - other._digit(place)
		if difference != 0:
			return signi(difference)
	return 0


func add(other: BigDecimal) -> BigDecimal:
	return _combine(other, 1)


## Subtraction below zero returns null.
func subtract(other: BigDecimal) -> BigDecimal:
	if compare(other) < 0:
		return null
	return _combine(other, -1)


func multiply(other: BigDecimal) -> BigDecimal:
	var digits := PackedByteArray()
	digits.resize(_digits.size() + other._digits.size())
	digits.fill(0)
	for i in _digits.size():
		var carry := 0
		for j in other._digits.size():
			# Normalize every cell immediately. Total <= 9 + 9*9 + 9.
			var total := digits[i + j] + _digits[i] * other._digits[j] + carry
			digits[i + j] = total % 10
			@warning_ignore("integer_division")
			carry = total / 10
		digits[i + other._digits.size()] = carry
	return _normalized(digits, _scale + other._scale)


## Integer quotient. Round once at the end. Division by zero returns null.
func divide_floor(divisor: BigDecimal) -> BigDecimal:
	return _divide(divisor, false)


func divide_ceil(divisor: BigDecimal) -> BigDecimal:
	return _divide(divisor, true)


func _divide(divisor: BigDecimal, round_up: bool) -> BigDecimal:
	if divisor._is_zero():
		return null
	# Dividing by one rounds a finite decimal without long division.
	if divisor._scale == 0 and divisor._digits.size() == 1 and divisor._digits[0] == 1:
		var whole := _normalized(_digits.slice(_scale), 0)
		if round_up and _scale > 0:
			return whole.add(divisor)
		return whole
	# Long division. Shift the divisor down one place per quotient digit.
	var places := maxi(0, _highest_place() - divisor._highest_place())
	var digits := PackedByteArray()
	digits.resize(places + 1)
	digits.fill(0)
	var remainder := self
	for place in range(places, -1, -1):
		var shifted := divisor._times_power_of_ten(place)
		while remainder.compare(shifted) >= 0:
			remainder = remainder._combine(shifted, -1)
			digits[place] += 1
	var quotient := _normalized(digits, 0)
	if round_up and not remainder._is_zero():
		return quotient.add(BigDecimal.parse("1"))
	return quotient


func _highest_place() -> int:
	var index := _digits.size() - 1
	while index > 0 and _digits[index] == 0:
		index -= 1
	return index - _scale


func _times_power_of_ten(places: int) -> BigDecimal:
	var digits := PackedByteArray()
	digits.resize(maxi(0, places - _scale))
	digits.fill(0)
	digits.append_array(_digits)
	return _normalized(digits, maxi(0, _scale - places))


func _combine(other: BigDecimal, direction: int) -> BigDecimal:
	var scale := maxi(_scale, other._scale)
	var width := maxi(_digits.size() - _scale, other._digits.size() - other._scale)
	var digits := PackedByteArray()
	var carry := 0
	for place in range(-scale, width):
		var total := _digit(place) + direction * other._digit(place) + carry
		digits.append(posmod(total, 10))
		carry = -1 if total < 0 else int(total >= 10)
	if carry > 0:
		digits.append(carry)
	return _normalized(digits, scale)


func _digit(place: int) -> int:
	var index := place + _scale
	return _digits[index] if index >= 0 and index < _digits.size() else 0


func _is_zero() -> bool:
	return _digits.size() == 1 and _digits[0] == 0


static func _normalized(digits: PackedByteArray, scale: int) -> BigDecimal:
	# Keep at least one digit before the point, even for values below one.
	var end := digits.size()
	while end > scale + 1 and digits[end - 1] == 0:
		end -= 1
	var start := 0
	while start < scale and digits[start] == 0:
		start += 1
	var result := BigDecimal.new()
	result._digits = digits.slice(start, end)
	result._scale = scale - start
	return result
