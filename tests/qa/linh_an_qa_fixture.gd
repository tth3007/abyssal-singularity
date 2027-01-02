class_name LinhAnQaFixture
extends RefCounted

class FaultStore extends LinhAnQaStore:
	var fault := ""

	func _write_file(slot: String, text: String) -> bool:
		if fault == "write":
			return false
		return super(slot, text)

	func _replace(source: String, target: String) -> bool:
		if target == fault:
			return false
		return super(source, target)


var config := LinhAnConfigLoader.load_file().config
var clock := SaveFixture.Clock.new()
var directory := "user://r7-test-%d-%d" % [OS.get_process_id(), randi()]
var store := FaultStore.new(config, directory)
var session := LinhAnQaSession.new(config, SessionClock.new(clock), store)


func committed() -> LinhAnSave:
	return LinhAnQaStore.new(config, directory).read()


func encoded() -> String:
	var result := committed()
	if result == null:
		return ""
	return LinhAnSave.encode(config, "qa", result.state, result.saved_utc_ms)


func wallet() -> Dictionary:
	var balances := {}
	for id in session.snapshot().sigils:
		balances[id] = session.snapshot().sigils[id].stones.serialize()
	return balances


func cleanup() -> bool:
	# Only this fixture's per-test root can be removed.
	for profile: String in ["qa", "real"]:
		var path := directory.path_join(profile)
		if not DirAccess.dir_exists_absolute(path):
			continue
		for filename: String in DirAccess.get_files_at(path):
			if DirAccess.remove_absolute(path.path_join(filename)) != OK:
				return false
		if DirAccess.remove_absolute(path) != OK:
			return false
	return DirAccess.remove_absolute(directory) == OK
