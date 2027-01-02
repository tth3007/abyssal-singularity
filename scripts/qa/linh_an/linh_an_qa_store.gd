class_name LinhAnQaStore
extends LinhAnStore

## Only the QA composition root may create this store. The production Main
## neither constructs it nor exposes its controller. Test roots are restricted
## to a dedicated per-test namespace, never a real, V1 or V2 save path.
const QA_ROOT := "user://core_v3"
const TEST_ROOT_PREFIX := "user://r7-test-"


func _init(config: LinhAnConfig, root := QA_ROOT) -> void:
	super(config, true, root)


func qa_path_valid() -> bool:
	if _profile != "qa" or _config == null:
		return false
	if _path == QA_ROOT.path_join("qa"):
		return true
	var root := _path.get_base_dir()
	if not root.begins_with(TEST_ROOT_PREFIX) or _path != root.path_join("qa"):
		return false
	var suffix := root.trim_prefix(TEST_ROOT_PREFIX).split("-")
	return suffix.size() == 2 and _digits_only(suffix[0]) and _digits_only(suffix[1])


func _digits_only(value: String) -> bool:
	if value.is_empty():
		return false
	for index in value.length():
		var digit := value.unicode_at(index)
		if digit < 48 or digit > 57:
			return false
	return true


func read() -> LinhAnSave:
	if not qa_path_valid():
		_opened = false
		error = "V3 QA save path rejected"
		return null
	return super()


func write(state: LinhAnState, utc_ms: int) -> bool:
	if not qa_path_valid():
		_opened = false
		error = "V3 QA save path rejected"
		return false
	return super(state, utc_ms)
