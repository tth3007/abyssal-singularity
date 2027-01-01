class_name PurificationQuote
extends MatterPurchaseQuote

var tier_id: String:
	get: return item_id
	set(value): item_id = value
var bought: int:
	get: return level
	set(value): level = value
