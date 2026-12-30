class_name MasteryTiers
extends RefCounted


static func highest(cycles: BigNumber, milestones: Array[MasteryMilestoneConfig]) -> float:
	var bonus := 0.0
	for milestone: MasteryMilestoneConfig in milestones:
		if cycles.compare(milestone.threshold) < 0:
			break
		bonus = milestone.bonus
	return bonus
