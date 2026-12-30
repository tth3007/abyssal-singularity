class_name AwakeningState
extends RefCounted

# TS is independent of lifetime. Revision covers commands, not passive production.
var ts := 0
var revision := 0
var legacy_pairs: Array[String] = []
var purchased_pairs: Array[String] = []
var purchased_forms: Array[String] = []
var selected := "tu_linh"
var slots: Array[String] = []
var ranks: Dictionary[String, int] = {}
var diagnostics: Array[String] = []
var legacy_payload := ""


func _init(config: AwakeningConfig = null) -> void:
	if config != null:
		slots = config.forms[selected].slots.duplicate()


func snapshot() -> Dictionary:
	return {
		"ts": ts, "revision": revision, "legacy_pairs": legacy_pairs.duplicate(),
		"purchased_pairs": purchased_pairs.duplicate(), "purchased_forms": purchased_forms.duplicate(),
		"selected": selected, "slots": slots.duplicate(), "ranks": ranks.duplicate(),
		"diagnostics": diagnostics.duplicate(), "legacy_payload": legacy_payload,
	}


func copy() -> AwakeningState:
	var result := AwakeningState.new()
	result.ts = ts
	result.revision = revision
	result.legacy_pairs = legacy_pairs.duplicate()
	result.purchased_pairs = purchased_pairs.duplicate()
	result.purchased_forms = purchased_forms.duplicate()
	result.selected = selected
	result.slots = slots.duplicate()
	result.ranks = ranks.duplicate()
	result.diagnostics = diagnostics.duplicate()
	result.legacy_payload = legacy_payload
	return result


func owns_pair(config: AwakeningConfig, id: String) -> bool:
	return id in config.defaults or id in legacy_pairs or id in purchased_pairs


func can_link(config: AwakeningConfig, id: String) -> bool:
	return config.pairs.has(id) and ts >= config.pairs[id].ts and owns_pair(config, id)


func can_select(config: AwakeningConfig, id: String) -> bool:
	return config.forms.has(id) and ts >= config.forms[id].ts \
		and (config.forms[id].price == 0 or id in purchased_forms)


func active_form(config: AwakeningConfig, open_count: int) -> String:
	if not can_select(config, selected):
		return ""
	var target := config.forms[selected].slots
	return selected if open_count == target.size() and slots == target else ""


func gain_factor(config: AwakeningConfig, id: String, ascension: int) -> float:
	if ts < config.rank_ts or ascension < 1:
		return 1.0
	return 1.0 + config.gain_per_rank * ranks.get(id, 0)


# AS-014 may call this only on its staged build for a lower reset (1..9).
# Ordinary Rebirth and final Fusion retain the build.
func reset_lower_cycle(preferences: Array[String]) -> void:
	ts = 0
	for id: String in purchased_pairs:
		preferences.erase(id)
	purchased_pairs.clear()
	purchased_forms.clear()
	ranks.clear()
	selected = "tu_linh"
