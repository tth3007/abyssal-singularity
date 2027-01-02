class_name SaveFixture
extends RefCounted

class Clock extends TimeSource:
	var ticks := 500
	var wall := 1_700_000_000_987

	func ticks_ms() -> int:
		return ticks

	func utc_seconds() -> int:
		@warning_ignore("integer_division")
		return wall / 1000

	func utc_ms() -> int:
		return wall


class FaultStore extends LinhAnStore:
	var fault := ""
	var writes := 0

	func _write_file(slot: String, text: String) -> bool:
		writes += 1
		if fault == "write":
			return false
		if fault == "truncate":
			text = text.left(100)
		return super(slot, text)

	func _replace(source: String, target: String) -> bool:
		if target == fault:
			return false
		return super(source, target)


var check: Callable
var config := LinhAnConfigLoader.load_file().config
var clock := Clock.new()
var directory := "user://r4-test-%d-%d" % [OS.get_process_id(), randi()]
var path := directory.path_join("real")
var store := FaultStore.new(config, false, directory)


func player() -> LinhAnState:
	return LinhAnState.new(config)


func session() -> LinhAnSession:
	return LinhAnSession.new(config, SessionClock.new(clock), store)


func committed() -> LinhAnSave:
	return LinhAnStore.new(config, false, directory).read()


func seed_save(state: LinhAnState) -> bool:
	store.read()
	return store.write(state, clock.wall)


func encode(state: LinhAnState) -> String:
	return LinhAnSave.encode(config, "real", state, clock.wall)


func bytes(slot := LinhAnStore.PRIMARY) -> PackedByteArray:
	return FileAccess.get_file_as_bytes(path.path_join(slot))


func cleanup() -> bool:
	for profile: String in ["real", "qa"]:
		var folder := directory.path_join(profile)
		if not DirAccess.dir_exists_absolute(folder):
			continue
		for slot in DirAccess.get_files_at(folder):
			if DirAccess.remove_absolute(folder.path_join(slot)) != OK:
				return false
		if DirAccess.remove_absolute(folder) != OK:
			return false
	return DirAccess.remove_absolute(directory) == OK
