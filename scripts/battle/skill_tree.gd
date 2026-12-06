class_name SkillTree
extends Resource
## Kwiat umiejętności postaci (dane w data/skill_trees/): wszystkie miejsca na umiejętności,
## po 2 na płatek w każdym pierścieniu-etapie bloomu.

@export var slots: Array[SkillTreeSlot] = []


## Miejsca płatka `petal`, od środka na zewnątrz (pierścień, potem strona).
func petal_slots(petal: Petal.Kind) -> Array[SkillTreeSlot]:
	var result: Array[SkillTreeSlot] = slots.filter(func(s: SkillTreeSlot) -> bool: return s.skill.petal == petal)
	result.sort_custom(func(a: SkillTreeSlot, b: SkillTreeSlot) -> bool:
		return a.stage < b.stage or (a.stage == b.stage and a.side < b.side))
	return result
