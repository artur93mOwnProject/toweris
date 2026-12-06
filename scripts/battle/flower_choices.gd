class_name FlowerChoices
extends RefCounted
## Co można wybrać w kwiecie walki dla postaci: komendy (BattleCommand); komenda jest zamkniętym pąkiem,
## gdy nie ma czego wybrać (brak umiejętności, plecaka albo ucieczka zablokowana). Umiejętności to lista
## na papierze obok kwiatu, pogrupowana po płatkach (Petal).


## Czy komenda jest dostępna: `can_equip` = jest plecak z bronią, `can_flee` = walka pozwala uciec.
static func is_command_open(command: BattleCommand.Kind, member: Battler, can_equip: bool, can_flee: bool) -> bool:
	match command:
		BattleCommand.Kind.SKILLS:
			return not member.skills.prepared.is_empty()
		BattleCommand.Kind.ITEMS:
			return can_equip
		BattleCommand.Kind.FLEE:
			return can_flee
	return true


## Lista przygotowanych umiejętności w walce: pogrupowane po płatkach (kolejność Petal.ORDER), w płatku w kolejności nauki.
static func skills(member: Battler) -> Array[Skill]:
	var result: Array[Skill] = []
	for petal in Petal.ORDER:
		for skill in member.skills.prepared:
			if skill.petal == petal:
				result.append(skill)
	return result
