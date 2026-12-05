class_name FlowerChoices
extends RefCounted
## Co można wybrać w menu-kwiecie dla postaci: pięć płatków (Petal.ORDER) i pąk w środku (ekwipunek).
## Płatek jest otwarty, gdy postać ma w nim jakieś działanie; zamknięty płatek to pąk, który jeszcze
## nie rozkwitł (rozwiną go nowe umiejętności). Działanie to umiejętność albo zwykły atak (null) w Ostrzu.

const BUD := -1  ## środek kwiatu: ekwipunek (Equip)


## Kolejne miejsca na kwiecie: płatki zgodnie z ruchem wskazówek zegara, na końcu pąk (gdy jest ekwipunek).
static func slots(can_equip: bool) -> Array[int]:
	var result: Array[int] = []
	for kind in Petal.ORDER:
		result.append(kind)
	if can_equip:
		result.append(BUD)
	return result


## Działania płatka: w Ostrzu najpierw zwykły atak (null), potem umiejętności tego płatka.
static func actions(petal: Petal.Kind, member: Battler) -> Array[Skill]:
	var result: Array[Skill] = []
	if petal == Petal.Kind.BLADE:
		result.append(null)
	for skill in member.skills:
		if skill.petal == petal:
			result.append(skill)
	return result


## Czy płatek już rozkwitł (ma działania); pąk w środku jest zawsze otwarty.
static func is_open(slot: int, member: Battler) -> bool:
	return slot == BUD or not actions(slot as Petal.Kind, member).is_empty()
