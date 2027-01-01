class_name ShellReadiness
extends RefCounted
## Use real readiness quotes and the existing Talent view, caching only the budget display.
var _talent_key: Array = []
var _talent_ready := false


func refresh(shell: Variant, view: Dictionary, rebirth: bool, breakthrough: bool) -> void:
	var active: bool = view.active
	shell._navigation.set_readiness(active and rebirth, active and breakthrough)
	if not view.access.get("talent", false):
		_talent_key.clear()
		_talent_ready = false
	elif shell._runes.visible:
		var key := [view.awakening.revision, view.awakening.ts, view.singularity.count]
		if key != _talent_key:
			_talent_key = key
			var talent: Dictionary = shell._game.ui_snapshot("x1", "talent").get("talent", {})
			_talent_ready = int(talent.get("available", 0)) > 0
	shell._runes._orbit.set_talent_ready(active and _talent_ready and view.access.get("talent", false))
