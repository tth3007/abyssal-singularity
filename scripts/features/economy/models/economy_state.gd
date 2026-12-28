class_name EconomyState
extends RefCounted

var essence := BigNumber.new()
var soul_shards := BigNumber.new()


func spend_essence(cost: BigNumber) -> bool:
	var after := essence.sub(cost)
	if after == null:
		return false
	essence = after
	return true


func snapshot() -> Dictionary:
	return {"essence": essence.serialize(), "soul_shards": soul_shards.serialize()}
