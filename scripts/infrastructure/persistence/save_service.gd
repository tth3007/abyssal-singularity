class_name SaveService
extends RefCounted

const REAL := "user://core_v2/real"
const QA := "user://core_v2/qa"
const MAIN := "save.json"
const TEMP := "save.tmp"
const BACKUP := "save.bak"

var _root: String
var _codec: SaveCodec
var _observed := {}
var _source := SaveResult.Code.UNAVAILABLE


func _init(codec: SaveCodec, directory: String = REAL) -> void:
	_codec = codec
	_root = directory


static func qa_enabled() -> bool:
	return OS.has_feature("abyssal_qa") or (OS.has_feature("editor") and not OS.has_feature("template")
		and FileAccess.file_exists("res://tests/run_gm.gd") and "--qa-gm" in OS.get_cmdline_user_args())


# Refuse the original slots even if a caller passes a legacy directory.
static func safe_directory(directory: String) -> bool:
	var path := ProjectSettings.globalize_path(directory).simplify_path().trim_suffix("/")
	var user := ProjectSettings.globalize_path("user://").simplify_path().trim_suffix("/")
	if path in [user, user.path_join("qa_gm")]:
		return false
	if path.begins_with(user.path_join("core_v2") + "/"):
		var allowed := QA if qa_enabled() else REAL
		if path != ProjectSettings.globalize_path(allowed).simplify_path():
			return false
		var root := DirAccess.open("user://")
		if root == null or root.is_link("core_v2"):
			return false
		var core := DirAccess.open("user://core_v2")
		if core != null and core.is_link(path.get_file()):
			return false
	return true


# Reading never changes files. A future schema in any slot protects the set.
func load_game() -> SaveResult:
	_observed = _read_all()
	_source = SaveResult.Code.UNAVAILABLE
	if _observed.is_empty():
		return SaveResult.new(SaveResult.Code.IO_ERROR)
	var slots := {}
	for name: String in _observed:
		if _observed[name] == null:
			continue
		var result := _decode_bytes(_observed[name])
		if result.code in [SaveResult.Code.FUTURE_VERSION, SaveResult.Code.INCOMPATIBLE]:
			return result
		slots[name] = result
	var selected := _select(slots)
	if selected.state != null or selected.code == SaveResult.Code.EMPTY:
		_source = selected.code
	return selected


func _select(slots: Dictionary) -> SaveResult:
	if slots.is_empty():
		return SaveResult.new(SaveResult.Code.EMPTY)
	if slots.has(MAIN) and slots[MAIN].state != null:
		return slots[MAIN]
	# A missing main after rotation leaves a verified temp and the old backup.
	var fallbacks := [BACKUP, TEMP] if slots.has(MAIN) else [TEMP, BACKUP]
	for name: String in fallbacks:
		if slots.has(name) and slots[name].state != null:
			var result: SaveResult = slots[name]
			result.code = SaveResult.Code.RECOVERED_BACKUP if name == BACKUP else SaveResult.Code.RECOVERED_TEMP
			return result
	return SaveResult.new(SaveResult.Code.CORRUPT)


func save_game(state: GameState, timestamp: int, remainder: float, keep_backup := false) -> SaveResult.Code:
	if _source == SaveResult.Code.UNAVAILABLE:
		return SaveResult.Code.UNAVAILABLE
	var bytes := _codec.encode(state, timestamp, remainder).to_utf8_buffer()
	if _decode_bytes(bytes).state == null:
		return SaveResult.Code.INVALID_STATE
	# Never overwrite files replaced externally since the last successful read.
	if _read_all() != _observed:
		return SaveResult.Code.STORAGE_CHANGED
	# A session handoff may flush live progress, but must keep the previous backup.
	if keep_backup and _source in [SaveResult.Code.RECOVERED_BACKUP, SaveResult.Code.RECOVERED_TEMP]:
		return SaveResult.Code.UNAVAILABLE
	if keep_backup and _source == SaveResult.Code.LOADED:
		if _observed[MAIN] == bytes:
			return SaveResult.Code.SAVED
	if _source == SaveResult.Code.RECOVERED_TEMP:
		if not _rename(TEMP, MAIN):
			return SaveResult.Code.IO_ERROR
		_observed[MAIN] = _observed[TEMP]
		_observed[TEMP] = null
		_source = SaveResult.Code.LOADED
	if not _write_temp(bytes):
		return SaveResult.Code.IO_ERROR
	var staged := _read_all()
	_observed[TEMP] = bytes
	if staged != _observed or _decode_bytes(staged[TEMP]).state == null:
		return SaveResult.Code.IO_ERROR
	return _replace(keep_backup)


func _replace(keep_backup: bool) -> SaveResult.Code:
	# Rotate only a previously validated main. Recovery must keep the good backup.
	var rotate := _source == SaveResult.Code.LOADED and not keep_backup
	if rotate:
		if not _rename(MAIN, BACKUP):
			return SaveResult.Code.IO_ERROR
		_observed[BACKUP] = _observed[MAIN]
		_observed[MAIN] = null
	if not _rename(TEMP, MAIN):
		if rotate:
			if not _rename(BACKUP, MAIN):
				_source = SaveResult.Code.UNAVAILABLE
				return SaveResult.Code.IO_ERROR
			_observed[MAIN] = _observed[BACKUP]
			_observed[BACKUP] = null
		return SaveResult.Code.IO_ERROR
	_observed[MAIN] = _observed[TEMP]
	_observed[TEMP] = null
	_source = SaveResult.Code.LOADED
	return SaveResult.Code.SAVED


func _rename(from: String, to: String) -> bool:
	return DirAccess.rename_absolute(_root.path_join(from), _root.path_join(to)) == OK


func _write_temp(bytes: PackedByteArray) -> bool:
	var file := FileAccess.open(_root.path_join(TEMP), FileAccess.WRITE)
	if file == null:
		return false
	var written := file.store_buffer(bytes)
	file.flush()
	var success := written and file.get_error() == OK
	file.close()
	return success


func _read_all() -> Dictionary:
	var files := {}
	if not safe_directory(_root):
		return {}
	var dir := DirAccess.open(_root)
	if dir == null:
		return {}
	for name: String in [MAIN, TEMP, BACKUP]:
		if dir.is_link(name) or dir.dir_exists(name):
			return {}
		files[name] = null
		if not dir.file_exists(name):
			continue
		var file := FileAccess.open(_root.path_join(name), FileAccess.READ)
		if file == null:
			return {}
		var length := file.get_length()
		var bytes := file.get_buffer(length)
		var success := file.get_error() == OK and bytes.size() == length
		file.close()
		if not success:
			return {}
		files[name] = bytes
	return files


func _decode_bytes(bytes: PackedByteArray) -> SaveResult:
	var text := bytes.get_string_from_utf8()
	if text.to_utf8_buffer() != bytes:
		return SaveResult.new(SaveResult.Code.CORRUPT)
	return _codec.decode(text)
