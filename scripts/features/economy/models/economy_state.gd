class_name EconomyState
extends RefCounted

var essence := BigNumber.new()


func snapshot() -> Dictionary:
	return {"essence": essence.serialize()}
