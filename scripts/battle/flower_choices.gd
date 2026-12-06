class_name FlowerChoices
extends RefCounted
## Co można wybrać w kwiecie walki dla postaci: komendy (BattleCommand); komenda jest przygaszonym płatkiem,
## gdy nie ma czego wybrać (brak umiejętności, przedmiotów albo plecaka z bronią). Umiejętności to lista
## na papierze obok kwiatu, pogrupowana po płatkach (Petal).


## Czy komenda jest dostępna: `can_equip` = jest plecak z bronią.
static func is_command_open(command: BattleCommand.Kind, member: Battler, can_equip: bool) -> bool:
	match command:
		BattleCommand.Kind.SKILLS:
			return not member.skills.prepared.is_empty()
		BattleCommand.Kind.ITEMS:
			return false  # mikstury i kamienie dojdą ze sklepem
		BattleCommand.Kind.EQUIP:
			return can_equip
	return true


## Lista przygotowanych umiejętności w walce: pogrupowane po płatkach (kolejność Petal.ORDER), w płatku w kolejności nauki.
static func skills(member: Battler) -> Array[Skill]:
	var result: Array[Skill] = []
	for petal in Petal.ORDER:
		for skill in member.skills.prepared:
			if skill.petal == petal:
				result.append(skill)
	return result
