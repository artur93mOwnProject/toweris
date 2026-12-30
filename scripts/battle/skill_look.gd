class_name SkillLook
extends Resource
## Jak wygląda umiejętność w walce (bez reguł): ruch bohatera, pocisk i efekt na celu.
## Umiejętność z pociskiem rzuca się z miejsca; bez pocisku cios wymaga doskoku.

@export var motion := Motion.CAST  ## ruch z klasy Motion
@export var projectile: BattleClip  ## leci do celu; null = nic nie leci
@export var effect: BattleClip  ## gra na celu (przy leczeniu i aurach na sojuszniku)
@export var forward := 0  ## efekt tyle pikseli przed postacią, w stronę wrogów (sadzonka obok bohatera)


## Rzut bronią (igły): zwykły zamach i pocisk, bez efektu na celu.
static func throwing(clip: BattleClip) -> SkillLook:
	var look := SkillLook.new()
	look.motion = Motion.ATTACK
	look.projectile = clip
	return look


func is_ranged() -> bool:
	return projectile != null
