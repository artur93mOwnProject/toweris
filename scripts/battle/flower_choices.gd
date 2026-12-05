class_name FlowerChoices
extends RefCounted
## Co można wybrać w kwiecie walki dla postaci. Pierwszy kwiat: komendy (BattleCommand); komenda jest
## zamkniętym pąkiem, gdy nie ma czego wybrać (brak umiejętności, plecaka albo ucieczka zablokowana).
## Drugi kwiat (Umiejętności): płatki umiejętności (Petal), otwarte, gdy postać zna w nich umiejętność.


## Czy komenda jest dostępna: `can_equip` = jest plecak z bronią, `can_flee` = walka pozwala uciec.
static func is_command_open(command: BattleCommand.Kind, member: Battler, can_equip: bool, can_flee: bool) -> bool:
	match command:
		BattleCommand.Kind.SKILLS:
			return not member.skills.is_empty()
		BattleCommand.Kind.ITEMS:
			return can_equip
		BattleCommand.Kind.FLEE:
			return can_flee
	return true


## Umiejętności płatka `petal`, w kolejności nauki.
static func actions(petal: Petal.Kind, member: Battler) -> Array[Skill]:
	var result: Array[Skill] = []
	for skill in member.skills:
		if skill.petal == petal:
			result.append(skill)
	return result


## Czy płatek umiejętności już rozkwitł (postać zna w nim umiejętność).
static func is_open(petal: Petal.Kind, member: Battler) -> bool:
	return not actions(petal, member).is_empty()


## Pierwszy rozkwitły płatek umiejętności (od niego startuje wybór); BLADE, gdy żaden.
static func first_open(member: Battler) -> Petal.Kind:
	for kind in Petal.ORDER:
		if is_open(kind, member):
			return kind
	return Petal.Kind.BLADE
