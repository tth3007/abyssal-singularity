class_name SaveResult
extends RefCounted

enum Code {
	EMPTY, LOADED, RECOVERED_BACKUP, RECOVERED_TEMP,
	SAVED, CORRUPT, FUTURE_VERSION, IO_ERROR, STORAGE_CHANGED, INVALID_STATE, UNAVAILABLE,
}

var code: Code
var state: GameState
var saved_at_unix: int
var remainder: float
var migrated := false


func _init(status: Code) -> void:
	code = status
