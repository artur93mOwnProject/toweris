class_name SkillInfo
extends RefCounted
## Co karta umiejętności w walce mówi o umiejętności, bez sceny (do testów): zakres obrażeń w rękach
## danej postaci (z bronią, którą ma teraz założoną) i cechy jako klucze tłumaczeń.

const TRAIT_BREAKS_GUARD := "SKILL_TRAIT_BREAKS_GUARD"
const TRAIT_WEAPON := {  ## cecha „wymaga broni” dla rodzaju broni
	Item.WeaponKind.BLADE: "SKILL_TRAIT_NEEDS_BLADE",
}


## Najmniejsze i największe obrażenia, jakie `user` zada umiejętnością `skill` (jak Battler.roll_damage).
static func damage_range(user: Battler, skill: Skill) -> Vector2i:
	return Vector2i(roundi(user.attack_min() * skill.power), roundi(user.attack_max() * skill.power))


## Czy umiejętność w ogóle zadaje obrażenia (wzmocnienia i leczenie nie mają zakresu).
static func deals_damage(skill: Skill) -> bool:
	return skill.power > 0.0


## Klucze tłumaczeń cech umiejętności w stałej kolejności (pancerz, potem broń).
static func traits(skill: Skill) -> Array[String]:
	var result: Array[String] = []
	if skill.breaks_guard:
		result.append(TRAIT_BREAKS_GUARD)
	if TRAIT_WEAPON.has(skill.required_weapon):
		result.append(TRAIT_WEAPON[skill.required_weapon])
	return result
