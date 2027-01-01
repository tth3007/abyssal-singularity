class_name GameSaveNotifications
extends RefCounted
## A frame can contain several Phantom commits. Preserve their order so an
## earlier success never clears the warning from a later failed write.

var _succeeded: Signal
var _failed: Signal
var _pending: Array[SaveResult.Code] = []


func _init(succeeded: Signal, failed: Signal) -> void:
	_succeeded = succeeded
	_failed = failed


func record(status: SaveResult.Code) -> void:
	if status != SaveResult.Code.SAVED:
		push_warning("Save failed: " + SaveResult.Code.keys()[status])
		if _pending.is_empty():
			_failed.emit(status)
			return
	_pending.append(status)


# Called by the outer mutation only, after the committed state is visible.
func publish() -> void:
	if _pending.is_empty():
		return
	var outcomes := _pending
	_pending = []
	for status: SaveResult.Code in outcomes:
		if status == SaveResult.Code.SAVED:
			_succeeded.emit()
		else:
			_failed.emit(status)
