extends SceneTree

class FakeTimeSource extends TimeSource:
	var tick := 500
	var utc := 1700000000

	func ticks_ms() -> int:
		return tick

	func utc_seconds() -> int:
		return utc

	func utc_ms() -> int:
		return utc * 1000


var _checks := 0
var _failures := 0


func _initialize() -> void:
	# Lifecycle tests add the actual main scene to a ready SceneTree.
	_run.call_deferred()


func _run() -> void:
	# A script error can abort a function without terminating Godot.
	# Only report success after all suites return their completion flag.
	var suites := [_serialization, _arithmetic, _rounding, _time, _resources, _config,
		_fixtures, _transactions, _milestones, _production, _storage, _progression, _offline, _persistence, _session_ui]
	for suite: Callable in suites:
		if suite.call() != true:
			printerr("Incomplete suite: ", suite.get_method())
			quit(1)
			return
	if _failures > 0 or _checks == 0:
		printerr("%d failed / %d checks" % [_failures, _checks])
		quit(1)
		return
	print("Core V3 PASS: %d checks" % _checks)
	quit(0)


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FAIL: ", label)


func _expect(actual: BigDecimal, expected: String, label: String) -> void:
	var value := actual.serialize() if actual != null else "<null>"
	_check(value == expected, "%s expected %s, got %s" % [label, expected, value])


func _serialization() -> bool:
	for value: String in [
		"0", "1", "0.5", "0.00001", "9007199254740991", "9007199254740992",
		"9007199254740993", "9223372036854775808", "1000000000000000000000000000000.5"
	]:
		var encoded := JSON.stringify(BigDecimal.parse(value).serialize())
		var decoded: String = JSON.parse_string(encoded)
		_expect(BigDecimal.parse(decoded), value, "JSON string round trip")
	for value: String in [
		"", " ", "-1", "-0", "+1", "01", "00.5", ".5", "1.", ".", "1.0",
		"0.50", "1..5", "1e3", "1,5", "1 2", "1\n", "２", "NaN", "inf"
	]:
		_check(BigDecimal.parse(value) == null, "reject " + value)
	for invalid: Variant in [null, false, 1, 0.5, [], {}]:
		_check(BigDecimal.parse(invalid) == null, "reject non-string")
	return true


func _arithmetic() -> bool:
	var zero := BigDecimal.parse("0")
	var one := BigDecimal.parse("1")
	var half := BigDecimal.parse("0.5")
	var boundary := BigDecimal.parse("9007199254740992")
	_expect(boundary.subtract(one), "9007199254740991", "below 2^53")
	_expect(boundary.add(one), "9007199254740993", "above 2^53")
	_check(boundary.compare(boundary.add(half)) == -1, "fractional order")
	_check(one.compare(half) == 1, "integer order")
	_check(half.add(half).compare(one) == 0, "equal")
	_check(half.subtract(one) == null, "underflow")
	_expect(half.subtract(half), "0", "cancel")
	_expect(half.multiply(half), "0.25", "fractional product")
	var large := BigDecimal.parse("999999999999999999999999999999999")
	_expect(large.add(half).add(half), "1000000000000000000000000000000000", "carry")
	_expect(large.add(one).subtract(half), large.serialize() + ".5", "borrow")
	_expect(large.multiply(zero), "0", "zero product")
	_expect(large.multiply(large),
		"999999999999999999999999999999998000000000000000000000000000000001",
		"wide product")
	_expect(large.multiply(large).divide_floor(large), large.serialize(), "wide quotient")
	_expect(large, "9".repeat(33), "operands unchanged")
	return true


func _rounding() -> bool:
	var zero := BigDecimal.parse("0")
	var one := BigDecimal.parse("1")
	var three := BigDecimal.parse("3")
	_check(one.divide_floor(zero) == null and zero.divide_ceil(zero) == null, "zero divisor")
	_expect(zero.divide_ceil(one), "0", "zero quotient")
	_expect(one.divide_floor(three), "0", "floor")
	_expect(one.divide_ceil(three), "1", "ceil")
	_expect(one.divide_ceil(BigDecimal.parse("0.0001")), "10000", "small divisor")
	_expect(BigDecimal.parse("1.75").divide_floor(BigDecimal.parse("0.5")), "3", "fraction floor")
	_expect(BigDecimal.parse("1.75").divide_ceil(BigDecimal.parse("0.5")), "4", "fraction ceil")
	_expect(BigDecimal.parse("0.5").divide_floor(one), "0", "drop fraction")
	_expect(BigDecimal.parse("0.5").divide_ceil(one), "1", "round up fraction")
	_expect(BigDecimal.parse("99").divide_ceil(one), "99", "already whole")
	var ten := BigDecimal.parse("10")
	var eleven := BigDecimal.parse("11")
	_expect(BigDecimal.parse("90").multiply(eleven).divide_ceil(ten), "99", "exact division")
	var a := eleven.divide_ceil(ten)
	var b := BigDecimal.parse("12").divide_ceil(ten)
	_expect(a.add(b), "4", "sum rounded terms independently")
	var product := BigDecimal.parse("699840")
	var factor := BigDecimal.parse("1.1")
	for i in 298:
		product = product.multiply(factor)
	_expect(product.divide_ceil(one), "1513627252539247762", "round only after 298 factors")
	return true


func _time() -> bool:
	var source := FakeTimeSource.new()
	var clock := SessionClock.new(source)
	_check(clock.elapsed_ms() == 0, "session origin")
	source.tick += 1234
	source.utc -= 600
	_check(clock.elapsed_ms() == 1234, "elapsed unaffected by wall clock rollback")
	_check(clock.utc_seconds() == 1699999400, "UTC follows source")
	source.utc += 7200
	_check(clock.elapsed_ms() == 1234, "UTC advance alone does not advance elapsed time")
	return true


func _resources() -> bool:
	_check(load("res://resources/themes/dark_fantasy.tres") is Theme, "theme and font")
	_check(load("res://assets/ui/backgrounds/rune_nebula_cover.tres") is AtlasTexture, "atlas")
	return true


func _config() -> bool:
	return LinhAnConfigTests.run(_check)


func _fixtures() -> bool:
	return LinhAnFixtureTests.run(_check)


func _transactions() -> bool:
	return LinhAnTransactionTests.new().run(_check)


func _production() -> bool:
	return preload("res://tests/linh_an/production_tests.gd").new().run(_check)


func _storage() -> bool:
	return StoreTests.new().run(_check)


func _offline() -> bool:
	return OfflineTests.new().run(_check)


func _persistence() -> bool:
	return PersistenceTests.new().run(_check)


func _session_ui() -> bool:
	return SessionUITests.new().run(_check)


func _milestones() -> bool:
	return MilestoneTests.new().run(_check)


func _progression() -> bool:
	return ProgressionTests.new().run(_check)
