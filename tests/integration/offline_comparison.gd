extends RefCounted

# Only summation order and off-grid binary64 phases may differ for a fixed rate.
# Inputs are detached snapshots. All counters and other fields must match exactly.
static func same_progress(a: Dictionary, b: Dictionary) -> bool:
	var one := BigNumber.deserialize(a.economy.essence)
	var two := BigNumber.deserialize(b.economy.essence)
	if absf(one.log10() - two.log10()) > 1e-12:
		return false
	a.economy.erase("essence")
	b.economy.erase("essence")
	for id: String in a.runes:
		if absf(a.runes[id].phase - b.runes[id].phase) > 1e-11:
			return false
		a.runes[id].erase("phase")
		b.runes[id].erase("phase")
	return a == b
