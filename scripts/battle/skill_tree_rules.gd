class_name SkillTreeRules
extends RefCounted
## Zasady kwiatu umiejętności bez sceny (do testów): co postać widzi w danym miejscu kwiatu i czy może
## podnieść rangę umiejętności za punkty rozwoju.

enum State { KNOWN, TEACHER, LOCKED }  ## znana / do nauczenia u nauczyciela / pierścień jeszcze zamknięty


static func state(user: Battler, slot: SkillTreeSlot) -> State:
	if user.skills.known.has(slot.skill):
		return State.KNOWN
	return State.TEACHER if slot.stage <= user.bloom_stage else State.LOCKED


## Ile punktów kosztuje następna ranga (0 = już maksymalna).
static func next_cost(user: Battler, skill: Skill) -> int:
	var rank := user.skills.rank(skill)
	return SkillLoadout.rank_cost(rank) if rank < SkillLoadout.MAX_RANK else 0


static func can_raise(user: Battler, skill: Skill) -> bool:
	var cost := next_cost(user, skill)
	return user.skills.known.has(skill) and cost > 0 and user.skill_points >= cost


## Podnosi rangę za punkty; false, gdy się nie da (nieznana, maksimum albo za mało punktów).
static func raise(user: Battler, skill: Skill) -> bool:
	if not can_raise(user, skill):
		return false
	user.skill_points -= next_cost(user, skill)
	return user.skills.raise(skill)
