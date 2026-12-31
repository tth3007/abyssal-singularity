class_name PurchaseResult
extends RefCounted

enum Code {
	OK, UNAVAILABLE, UNKNOWN_RUNE, ALREADY_UNLOCKED, LOCKED, INVALID_MODE,
	LEVEL_CAP, INSUFFICIENT_ESSENCE, NUMERIC_LIMIT
}

var ok: bool:
	get: return error_code == Code.OK
var error_code: Code
var message: String
var levels_bought: int


func _init(code: Code, detail: String = "", purchased: int = 0) -> void:
	error_code = code
	message = detail
	levels_bought = purchased


static func unavailable() -> PurchaseResult:
	return PurchaseResult.new(PurchaseResult.Code.UNAVAILABLE, "Game cannot accept purchases.")


static func unknown_rune() -> PurchaseResult:
	return PurchaseResult.new(PurchaseResult.Code.UNKNOWN_RUNE, "Unknown Rune.")
