class_name AwakeningConfig
extends RefCounted


class Unlock:
	var ts: int
	var price: int

	func _init(row: Dictionary) -> void:
		ts = row.ts
		price = row.price


class Form extends Unlock:
	var effect: String
	var bonus: float
	var slots: Array[String] = []

	func _init(row: Dictionary) -> void:
		super(row)
		effect = row.effect
		bonus = row.bonus
		slots.assign(row.slots)
		slots.make_read_only()


var pairs: Dictionary[String, Unlock] = {}
var forms: Dictionary[String, Form] = {}
var defaults: Array[String] = []
var rank_prices: Array[int] = []
var rank_ts: int
var gain_per_rank: float


func _init(permissions: Dictionary, templates: Dictionary, refinement: Dictionary) -> void:
	for id: String in permissions:
		pairs[id] = Unlock.new(permissions[id])
		if pairs[id].price == 0:
			defaults.append(id)
	for id: String in templates:
		forms[id] = Form.new(templates[id])
	rank_ts = refinement.ts
	gain_per_rank = refinement.gain_per_rank
	for price: Variant in refinement.prices:
		rank_prices.append(int(price))
	pairs.make_read_only()
	forms.make_read_only()
	defaults.make_read_only()
	rank_prices.make_read_only()
