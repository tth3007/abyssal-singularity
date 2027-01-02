extends RefCounted


func run(tree: SceneTree) -> PackedStringArray:
	var failures := PackedStringArray()
	var previous_locale := TranslationServer.get_locale()
	var expected := {
		"0": "0", "12.346": "12.3", "999": "999", "1e3": "1K",
		"9.99999e5": "1M", "9.999995e5": "1M", "1e6": "1M",
		"2.425e24": "2.4Sp", "1e63": "1Vg", "9.999e65": "999.9Vg",
		"9.999995e65": "1e66", "1e66": "1e66", "1e300": "1e300", "1e1000": "1e1000",
		"0.03": "3e-2", "0.000312": "3.1e-4", "0.14": "0.1",
		"8.25": "8.3", "8250": "8.3K", "1.25": "1.3", "2.25": "2.3",
		"999.96": "1K", "0.96": "1", "0.05": "5e-2",
	}
	for locale: String in ["en", "vi"]:
		TranslationServer.set_locale(locale)
		for input: String in expected:
			var value := BigNumber.parse(input).serialize()
			var original := value.duplicate()
			var target: String = expected[input]
			if locale == "vi":
				target = target.replace(".", ",")
			var shown := UiParts.localized_number(value)
			if shown != target or value != original:
				failures.append("%s idle amount %s: expected %s, got %s." % [locale, input, target, shown])
		var rate := "2"
		if UiParts.rate_number(1.98738333333333) != rate \
				or UiParts.rate_number(0.00198738333333333) != (rate + "e-3"):
			failures.append("Rate formatting must be bounded without hiding small nonzero values.")
		if UiParts.coefficient_number(1.005, true) != ("1,005" if locale == "vi" else "1.005"):
			failures.append("Small exponent increments remain visible.")
		if UiParts.coefficient_number(5.8785) != ("5,9" if locale == "vi" else "5.9"):
			failures.append("General multipliers use at most one decimal.")
		for item: Array in [[1.25, "1.25"], [0.9, "0.9"], [1.15, "1.15"]]:
			if UiParts.coefficient_number(item[0], false, 2) != UiParts.localized_decimal(item[1]):
				failures.append("Fixed coefficient two-decimal exception: " + str(item))
		for item: Array in [[0.1, "0.1"], [0.12, "0.12"], [0.996, "1"], [1.25, "1.3"], [0.0083, "8.3e-3"]]:
			if UiParts.speed_number(item[0]) != UiParts.localized_decimal(item[1]):
				failures.append("Speed precision threshold: " + str(item))
		if UiParts.coefficient_number(1.25) != UiParts.localized_decimal("1.3"):
			failures.append("General coefficient uses half-up like resource amounts.")
		var compact_expected := {"39.7627073818871": "39.8", "1.99406655342609": "2", "1.2345e6": "1.2M", "9.99999e5": "1M", "1.23456e300": "1.2e300"}
		for input: String in compact_expected:
			var value := BigNumber.parse(input).serialize()
			var original := value.duplicate()
			var target: String = compact_expected[input]
			if locale == "vi":
				target = target.replace(".", ",")
			var shown := UiParts.wallet_number(value)
			if shown != target or value != original:
				failures.append("%s compact wallet %s: expected %s, got %s." % [locale, input, target, shown])
	TranslationServer.set_locale(previous_locale)
	var root := Control.new()
	root.theme = preload("res://resources/themes/dark_fantasy.tres")
	tree.root.add_child(root)
	var bar := CosmicProgress.new()
	root.add_child(bar)
	bar.display_fraction(0.99)
	bar.display_fraction(0.0)
	if bar.value != 0.0:
		failures.append("A fast rune cycle must wrap immediately.")
	bar.display_fraction(0.65, true)
	bar.display_fraction(0.4, true)
	if not is_equal_approx(bar.ratio, 0.65):
		failures.append("Offline progress must not regress.")
	root.free()
	return failures
