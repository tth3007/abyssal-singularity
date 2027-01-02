class_name LinhAnStore
extends RefCounted

const PRIMARY := "player.sav"
const BACKUP := "player.bak"
const TEMP := "player.tmp"
const BACKUP_TEMP := "backup.tmp"

var error := ""
var recovered := false
var _config: LinhAnConfig
var _profile: String
var _path: String
var _expected := ""
var _opened := false


func _init(config: LinhAnConfig, qa := false, root := "user://core_v3") -> void:
	_config = config
	_profile = "qa" if qa else "real"
	_path = root.path_join(_profile)


## A null record with no error is a fresh profile. Never infer absence from open failure.
func read() -> LinhAnSave:
	error = ""
	recovered = false
	_opened = false
	if not _safe_path() or DirAccess.make_dir_recursive_absolute(_path) != OK:
		error = "Cannot access V3 save directory"
		return null
	var record := _select()
	_opened = error.is_empty()
	_expected = _encode(record.state, record.saved_utc_ms) if record != null else ""
	return record


func write(state: LinhAnState, utc_ms: int) -> bool:
	error = ""
	var payload := _encode(state, utc_ms)
	if not _opened or payload.is_empty():
		return _fail("Invalid or unopened V3 save")
	# Recheck the last committed generation, including before the first write.
	var current := _select()
	if not error.is_empty():
		return false
	var prior := _encode(current.state, current.saved_utc_ms) if current != null else ""
	if prior != _expected:
		return _fail("V3 save changed outside this session")
	if not _stage(TEMP, payload):
		return _fail("Cannot verify V3 temporary save")
	if current != null and not recovered:
		if not _stage(BACKUP_TEMP, prior) or not _replace(BACKUP_TEMP, BACKUP):
			return _fail("Cannot preserve previous V3 save")
	# The only commit point. Never rotate a corrupt primary onto the good backup.
	if not _replace(TEMP, PRIMARY):
		return _fail("Cannot publish V3 save")
	_expected = payload
	recovered = false
	return true


func _safe_path() -> bool:
	var root := _path.get_base_dir()
	var parent := DirAccess.open(root.get_base_dir())
	if parent != null and parent.is_link(root.get_file()):
		return false
	var base := DirAccess.open(root)
	if base != null and base.is_link(_profile):
		return false
	return not FileAccess.file_exists(root) and not FileAccess.file_exists(_path)


func _select() -> LinhAnSave:
	var directory := DirAccess.open(_path) if _safe_path() else null
	if directory == null or directory.list_dir_begin() != OK:
		error = "Cannot inspect V3 save directory"
		return null
	var files := []
	var name := directory.get_next()
	while not name.is_empty():
		if name in [PRIMARY, BACKUP, TEMP, BACKUP_TEMP]:
			if directory.current_is_dir() or directory.is_link(name):
				error = "Unsafe V3 save path: " + name
				return null
			files.append(name)
		name = directory.get_next()
	directory.list_dir_end()
	for slot: String in [PRIMARY, BACKUP]:
		if slot not in files:
			continue
		var record := _read_file(slot)
		if not error.is_empty():
			return null
		if record != null:
			recovered = slot == BACKUP
			return record
	if PRIMARY in files or BACKUP in files or BACKUP_TEMP in files:
		error = "No valid committed V3 save"
	# A lone TEMP is an uncommitted first initialization, never a player transaction.
	return null


func _encode(state: LinhAnState, utc_ms: int) -> String:
	return LinhAnSave.encode(_config, _profile, state, utc_ms)


func _read_file(slot: String) -> LinhAnSave:
	var file := FileAccess.open(_path.path_join(slot), FileAccess.READ)
	if file == null:
		error = "Cannot open V3 save: " + slot
		return null
	var length := file.get_length()
	if length == 0:
		return null
	var bytes := file.get_buffer(length)
	if bytes.size() != length or file.get_error() != OK:
		error = "Cannot read V3 save: " + slot
		return null
	file.close()
	# ASCII-only JSON followed by a checksum to detect even valid-looking bit flips.
	if length <= 65 or bytes[length - 65] != 10:
		return null
	var payload := bytes.slice(0, length - 65).get_string_from_ascii()
	if payload.to_ascii_buffer() != bytes.slice(0, length - 65) \
			or payload.sha256_text().to_ascii_buffer() != bytes.slice(length - 64):
		return null
	return LinhAnSave.decode(_config, _profile, payload)


func _stage(slot: String, payload: String) -> bool:
	if not _write_file(slot, payload + "\n" + payload.sha256_text()):
		return false
	var record := _read_file(slot)
	return record != null and _encode(record.state, record.saved_utc_ms) == payload


func _write_file(slot: String, text: String) -> bool:
	var file := FileAccess.open(_path.path_join(slot), FileAccess.WRITE)
	if file == null or not file.store_string(text):
		return false
	file.flush()
	var success := file.get_error() == OK
	file.close()
	return success


func _replace(source: String, target: String) -> bool:
	return DirAccess.rename_absolute(_path.path_join(source), _path.path_join(target)) == OK


func _fail(reason: String) -> bool:
	error = reason
	return false
