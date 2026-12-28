extends RefCounted

var failures := PackedStringArray()


func run() -> PackedStringArray:
	_check_parsing()
	_check_arithmetic()
	_check_limits()
	return failures


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _equal(value: BigNumber, expected: String, operation: String) -> void:
	_expect(value != null and value.compare(BigNumber.parse(expected)) == 0, operation)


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
