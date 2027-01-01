class_name SkillAction
extends RefCounted
## Działanie umiejętności, która nie jest ciosem (leczenie, wzmocnienia, klątwy, przywołania);
## bez sceny, do testów. Battle pokazuje wynik komunikatem.


## Nakłada działanie `skill` użytej przez `user` na `targets`; zwraca, ile HP przywrócono.
## Ranga umiejętności wzmacnia leczenie i siłę efektu, nie czas trwania.
static func apply(user: Battler, skill: Skill, targets: Array[Battler]) -> int:
	var strength := user.skills.rank_multiplier(skill)
	var healed := 0
	for target in targets:
		if skill.heal_ratio > 0.0:
			healed += target.heal(ceili(target.max_hp() * skill.heal_ratio * strength))
		inflict(user, skill, target)
	return healed


## Czy sidła na nic się nie zdadzą, bo szykowanego ciosu nie da się nimi zatrzymać (EnemyMove.ignores_snare).
static func is_wasted(skill: Skill, target: Battler) -> bool:
	return skill.has_status and skill.status == StatusSet.Kind.SNARED and target.is_charging() and target.charge.move.ignores_snare


## Nakłada na `target` efekt umiejętności (Skill.status), jeśli jakiś ma; używają go też ciosy z efektem (BattleRules.strike).
static func inflict(user: Battler, skill: Skill, target: Battler) -> void:
	if not skill.has_status:
		return
	var strength := user.skills.rank_multiplier(skill)
	if is_wasted(skill, target):
		return
	if skill.status == StatusSet.Kind.SNARED and target.is_charging():
		target.break_stance(user)  # sidła zrywają szykowany cios i przełamują
	elif skill.status == StatusSet.Kind.BURNING:
		target.status.add(skill.status, skill.status_turns, FireRules.damage(user, target, skill.status_value * strength))
	else:
		target.status.add(skill.status, skill.status_turns, skill.status_value * strength, target == user)


## Kogo obejmuje umiejętność bez wyboru celu: siebie, drużynę albo najbardziej rannego z drużyny.
static func allies_of(user: Battler, skill: Skill, party: Array[Battler]) -> Array[Battler]:
	var standing := BattleRules.standing(party)
	match skill.target:
		Skill.Target.PARTY:
			return standing
		Skill.Target.WOUNDED_ALLY:
			var worst := user
			for ally in standing:
				if float(ally.hp) / ally.max_hp() < float(worst.hp) / worst.max_hp():
					worst = ally
			return [worst]
	return [user]


## Obrażenia sadzonki właściciela `owner` (część jego zwykłego ciosu, po Obronie celu).
static func sapling_damage(owner: Battler, target: Battler, rng: RandomNumberGenerator) -> int:
	var damage := roundi(owner.roll_attack(rng) * owner.status.value(StatusSet.Kind.SAPLING))
	return DamageRules.mitigate(maxi(damage, 1), target.defense())
