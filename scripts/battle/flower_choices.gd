class_name FlowerChoices
extends RefCounted
## Co można wybrać w kwiecie walki dla postaci: komendy (BattleCommand); komenda jest przygaszonym płatkiem,
## gdy nie ma czego wybrać (brak umiejętności, przedmiotów do użycia albo plecaka). Umiejętności to lista
## na papierze obok kwiatu, pogrupowana po płatkach (Petal).


## Czy komenda jest dostępna; `inventory` = plecak drużyny (null = Ekwipunek i Przedmioty zamknięte).
static func is_command_open(command: BattleCommand.Kind, member: Battler, inventory: Inventory) -> bool:
	match command:
		BattleCommand.Kind.SKILLS:
			return not member.skills.prepared.is_empty()
		BattleCommand.Kind.ITEMS:
			return inventory != null and not inventory.usable().is_empty()
		BattleCommand.Kind.EQUIP:
			return inventory != null
	return true


## Lista przygotowanych umiejętności w walce: pogrupowane po płatkach (kolejność Petal.ORDER), w płatku w kolejności nauki.
static func skills(member: Battler) -> Array[Skill]:
	var result: Array[Skill] = []
	for petal in Petal.ORDER:
		for skill in member.skills.prepared:
			if skill.petal == petal:
				result.append(skill)
	return result
