class_name RangedRule
extends RefCounted
## Czy cios leci z daleka (bez sceny, do testów): umiejętność z pociskiem albo broń do rzucania. Taki cios dosięga
## potwora, który wzbił się za wysoko (EnemyMove.breaks_on_ranged).


static func is_ranged(attacker: Battler, skill: Skill) -> bool:
	if skill:
		return skill.look != null and skill.look.is_ranged()
	var weapon := attacker.equipment.weapon
	return weapon != null and weapon.projectile != null
