class_name TalentSchema
extends RefCounted


static func validate(settings: Dictionary, nodes: Dictionary, errors: PackedStringArray) -> void:
	if nodes.size() != 17 or not nodes.has(TalentSystem.ROOT):
		errors.append("talents: expected root and 16 branch nodes")
		return
	var root: Dictionary = nodes[TalentSystem.ROOT]
	if root.branch != "root" or root.prerequisite != "none" or root.condition != 0:
		errors.append("talents: invalid root")
	for node: Dictionary in nodes.values():
		if node.value > 1.0:
			errors.append("talents.%s: bonus must be at most 1" % node.id)
	if settings.max_points < settings.initial_points or settings.max_points > nodes.size():
		errors.append("talents: invalid point limits")
	for branch: String in TalentSystem.BRANCHES:
		var previous := TalentSystem.ROOT
		for tier: int in range(1, 5):
			var next := _successor(nodes, branch, previous)
			if next.is_empty():
				errors.append("talents.%s: expected one successor at tier %d" % [branch, tier])
				break
			if (nodes[next].condition > 0) != (tier == 4):
				errors.append("talents.%s: only capstones require a condition" % next)
			previous = next


static func _successor(nodes: Dictionary, branch: String, prerequisite: String) -> String:
	var successor := ""
	for id: String in nodes:
		var node: Dictionary = nodes[id]
		if node.branch == branch and node.prerequisite == prerequisite:
			if not successor.is_empty():
				return ""
			successor = id
	return successor
