class_name MonsterPose
extends RefCounted
## Jak stoi potwór w walce (nazwa animacji w SpriteFrames), żeby stan było widać na nim, a nie tylko w dymku:
## przełamany ma własną pozę, szykowany cios swoją (EnemyMove.pose), a boss w szale inne stanie.

const BROKEN := &"broken"
const RAGE := &"idle_rage"


static func of(enemy: Battler, raging: bool, frames: SpriteFrames) -> StringName:
	var wanted: Array[StringName] = []
	if enemy.is_broken():
		wanted.append(BROKEN)
	elif enemy.is_charging():
		wanted.append(enemy.charge.move.pose)
	if raging:
		wanted.append(RAGE)
	for pose in wanted:
		if not pose.is_empty() and frames.has_animation(pose):
			return pose
	return MonsterLook.IDLE
