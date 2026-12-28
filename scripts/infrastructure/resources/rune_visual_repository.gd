class_name RuneVisualRepository
extends RefCounted

var _id_pattern := RegEx.create_from_string("^[a-z][a-z0-9]*(?:_[a-z0-9]+)*\\z")
var _cache := {}


func lookup(rune_id: String, visual_id: String) -> RuneVisual:
	if _id_pattern.search(rune_id) == null or _id_pattern.search(visual_id) == null:
		return null
	if not _cache.has(visual_id):
		var path := "res://resources/runes/%s.tres" % visual_id
		_cache[visual_id] = ResourceLoader.load(path) as RuneVisual if ResourceLoader.exists(path) else null
	var visual: RuneVisual = _cache[visual_id]
	if visual == null or visual.rune_id != rune_id:
		return null
	return visual.duplicate(true) as RuneVisual
