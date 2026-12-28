extends RefCounted

var failures := PackedStringArray()


func run() -> PackedStringArray:
	_check_parsing()
	_check_arithmetic()
	_check_limits()
	_check_floor_boundaries()
	_check_round_trips()
	_check_powers()
	return failures


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _equal(value: BigNumber, expected: String, operation: String) -> void:
	_expect(value != null and value.compare(BigNumber.parse(expected)) == 0, operation)


func _close(value: BigNumber, expected: BigNumber) -> bool:
	if value == null:
		return false
	# For positive values, 3e-15 in log10 space bounds relative error below 7e-15.
	var ratio := value.div(expected)
	return ratio != null and absf(ratio.log10()) <= 3e-15


func _check_floor_boundaries() -> void:
	var cases := {
		"115": "115", "230": "230", "230.000001": "230",
		"229.999999": "229", "229.999999999999": "229",
		"1000000000000000.5": "1000000000000000",
	}
	for source: String in cases:
		_equal(BigNumber.parse(source).floor_approx(), cases[source], "Floor " + source)
	var mismatches := 0
	for integer: int in range(1, 10001):
		var number := BigNumber.parse(str(integer))
		if number.floor_approx().compare(number) != 0:
			mismatches += 1
	_expect(mismatches == 0, "Floor changed %d of 10000 integers" % mismatches)


func _stable_save(number: BigNumber) -> bool:
	var saved := number.serialize()
	if not saved.m is String or not saved.e is String:
		return false
	var restored := BigNumber.deserialize(saved)
	return _close(restored, number) and restored.serialize() == saved \
			and restored.compare(number) == 0 and restored.sub(number).compare(BigNumber.new()) == 0


func _check_round_trips() -> void:
	for source: String in ["9.999999999999998e9223372036854775807", "1.2345678901234567e-9223372036854775808"]:
		_expect(_stable_save(BigNumber.parse(source)), "Boundary save " + source)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2002
	var mismatches := 0
	for index: int in 10000:
		var source := "%d.%09d%07de%d" % [
			rng.randi_range(1, 9), rng.randi_range(0, 999999999),
			rng.randi_range(0, 9999999), rng.randi_range(-1000000, 1000000)
		]
		if not _stable_save(BigNumber.parse(source)):
			mismatches += 1
	_expect(mismatches == 0, "Unstable saves: %d of 10000 (seed 2002)" % mismatches)


func _check_powers() -> void:
	var large := BigNumber.parse("1.1e1000000000000000")
	_expect(_close(large.pow(2), BigNumber.parse("1.21e2000000000000000")), "Large square")
	var odd_power := BigNumber.parse("2").pow(13)
	_expect(_close(odd_power, BigNumber.parse("8192")), "Odd integer power")
	_expect(odd_power != null and odd_power.serialize() == {"m": "8.192", "e": "3"}, "Saved odd power")
	_equal(BigNumber.parse("2").pow(-3), "0.125", "Negative integer power")
	_equal(BigNumber.parse("1e9007199254740993").pow(2), "1e18014398509481986", "Exact int64 shift")
	_equal(BigNumber.parse("1e-4611686018427387904").pow(2), "1e-9223372036854775808", "Minimum square")
	_expect(BigNumber.parse("1e-4611686018427387905").pow(2) == null, "Square underflow")
	_expect(BigNumber.parse("1e3074457345618258603").pow(3) == null, "Accumulator overflow")
	_expect(BigNumber.parse("1e-9223372036854775808").pow(-1) == null, "Reciprocal overflow")
	var odd := BigNumber.parse("1.1e1000000000000001")
	_expect(_close(odd.pow(0.5), BigNumber.parse("3.3166247903554e500000000000000")), "Large root")
	_expect(_close(odd.pow(-0.5), BigNumber.parse("3.01511344577764e-500000000000001")), "Inverse root")
	var rounded_shift := BigNumber.parse("1e8000000000000001").pow(0.75)
	_expect(_close(rounded_shift, BigNumber.parse("5.62341325190349e6000000000000000")), "Fractional shift")
	_expect(_close(BigNumber.parse("4").pow(2.5), BigNumber.parse("32")), "Mixed power")
	_expect(BigNumber.parse("1e9007199254740992").pow(0.5) == null, "Real base exponent range")
	_expect(large.pow(9.5) == null, "Real result exponent range")
	_expect(BigNumber.parse("1").pow(BigNumber.EXACT_FLOAT_LIMIT) == null, "Exponent unit resolution")
	_expect(large.pow(NAN) == null and large.pow(1e30) == null, "Unsupported powers")


func _check_parsing() -> void:
	for invalid: String in ["", ".", "NaN", "Inf", "-1", "1e", "1e1e2", "1.2.3", " 1", "1e9223372036854775808", "1e-9223372036854775809"]:
		_expect(BigNumber.parse(invalid) == null, "Reject " + invalid)
	_expect(BigNumber.parse("0.00e999").serialize() == {"m":"0", "e":"0"}, "Canonical zero")
	_equal(BigNumber.parse("000.00125e1003"), "1.25e1000", "Decimal normalization")
	for source: String in ["0", "1.23456789012345e350", "1e9223372036854775807", "1e-9223372036854775808"]:
		var number := BigNumber.parse(source)
		_expect(number != null and BigNumber.deserialize(number.serialize()).compare(number) == 0, "Roundtrip " + source)
		_equal(BigNumber.parse(number.format()), source, "Format " + source)
	for invalid: Dictionary in [{}, {"m":1,"e":"0"}, {"m":"1","e":0}, {"m":"1e2","e":"0"}]:
		_expect(BigNumber.deserialize(invalid) == null, "Reject invalid save")


func _check_arithmetic() -> void:
	var big := BigNumber.parse("9e350")
	var unit := BigNumber.parse("1e350")
	var zero := BigNumber.new()
	_equal(big.add(unit), "1e351", "Carry")
	_equal(unit.sub(BigNumber.parse("9.99999999999999e349")), "1e335", "Adjacent decade debit")
	_equal(BigNumber.parse("1.00000000000001e350").sub(unit), "1e336", "Adjacent mantissa debit")
	_equal(unit.sub(unit), "0", "Cancellation")
	_expect(unit.sub(big) == null, "Negative result")
	_equal(unit.mul(big), "9e700", "Product")
	_equal(big.div(unit), "9", "Quotient")
	_expect(unit.div(zero) == null, "Zero divisor")
	_equal(zero.mul(big), "0", "Zero product")
	_equal(BigNumber.parse("1e400").pow(0.5), "1e200", "Fractional power")
	_equal(BigNumber.parse("1e400").pow(-0.5), "1e-200", "Negative power")
	_equal(zero.pow(0), "1", "Zeroth power")
	_expect(zero.pow(-1) == null and unit.pow(INF) == null, "Invalid powers")
	_expect(absf(big.log10() - 350.9542425094393) < 1e-12, "Logarithm")
	_equal(BigNumber.parse("123.75").floor_approx(), "123", "Floor")
	_equal(BigNumber.parse(".75").floor_approx(), "0", "Fraction floor")
	_equal(big.floor_approx(), "9e350", "Large floor")
	_equal(big, "9e350", "Operands stay unchanged")


func _check_limits() -> void:
	var high := BigNumber.parse("1e9223372036854775807")
	var low := BigNumber.parse("1e-9223372036854775808")
	_expect(high.serialize().e == "9223372036854775807", "Exact maximum exponent")
	_expect(low.serialize().e == "-9223372036854775808", "Exact minimum exponent")
	_equal(high.add(low), high.format(), "Alignment across int64 range")
	_equal(low.div(low), "1", "Division at minimum exponent")
	_equal(high.mul(low), "0.1", "Opposite exponent limits")
	_equal(BigNumber.parse("5e-9223372036854775808").mul(BigNumber.parse("2e-1")), low.format(), "Product carry rescues minimum exponent")
	_equal(high.div(BigNumber.parse("2e-1")), "5e9223372036854775807", "Division borrow rescues maximum exponent")
	_expect(BigNumber.parse("9e9223372036854775807").add(high) == null, "Addition carry overflow")
	_expect(high.mul(BigNumber.parse("10")) == null, "Product overflow")
	_expect(low.div(BigNumber.parse("10")) == null, "Quotient underflow")
	_expect(high.div(low) == null and low.div(high) == null, "Quotient range")
	_expect(high.pow(2) == null, "Unsupported real power range")
	_expect(BigNumber.parse("10e9223372036854775807") == null, "Normalization overflow")
	_expect(BigNumber.parse(".1e-9223372036854775808") == null, "Normalization underflow")
