class_name PurificationState
extends RefCounted

# Stable IDs in producer-to-product order.
const TIERS := ["star_realm", "nebula", "star_orb", "crystal"]

var owned: Array[BigNumber] = [BigNumber.new(), BigNumber.new(), BigNumber.new(), BigNumber.new()]
var bought: Array[int] = [0, 0, 0, 0]
var energy := BigNumber.new()


func copy() -> PurificationState:
	var next := PurificationState.new()
	next.owned = owned.duplicate()
	next.bought = bought.duplicate()
	next.energy = energy
	return next


func snapshot() -> Dictionary:
	var tiers := {}
	for index: int in TIERS.size():
		tiers[TIERS[index]] = {"owned": owned[index].serialize(), "bought": str(bought[index])}
	return {"tiers": tiers, "energy": energy.serialize()}
