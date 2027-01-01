class_name ProgressionResult
extends RefCounted

enum Code {
	OK, UNAVAILABLE, UNKNOWN_RUNE, LOCKED, BELOW_CAP, BELOW_THRESHOLD,
	UNKNOWN_UPGRADE, LEVEL_CAP, INSUFFICIENT_SHARDS, NUMERIC_LIMIT, SAVE_FAILED,
	UNKNOWN_PAIR, RESONANCE_CAPACITY, RESONANCE_OVERLAP, STALE_QUOTE, ALREADY_OWNED, INVALID_TARGET, INSUFFICIENT_POINTS,
	INSUFFICIENT_MATTER, INSUFFICIENT_ENERGY, ASCENSION_CAP
}

var ok: bool:
	get: return error_code == Code.OK
var error_code: Code
var message: String


func _init(code: Code, detail: String = "") -> void:
	error_code = code
	message = detail


static func unavailable() -> ProgressionResult:
	return ProgressionResult.new(Code.UNAVAILABLE, "Progression is unavailable.")
