class_name SkillInfo
extends RefCounted
## Co karta umiejętności w walce mówi o umiejętności, bez sceny (do testów): zakres obrażeń w rękach
## danej postaci (z bronią, którą ma teraz założoną) i cechy jako klucze tłumaczeń.

const TRAIT_SEPARATOR := ", "  ## czcionka nie ma „·”
const TRAIT_BREAKS_GUARD := "SKILL_TRAIT_BREAKS_GUARD"
const TRAIT_FINISHER := "SKILL_TRAIT_FINISHER"  ## mocniejsza na przełamanego
const TRAIT_PARTNER := "SKILL_TRAIT_PARTNER"  ## wspólna technika: z kim i ile SP dokłada
const TRAIT_WEAPON := {  ## cecha „wymaga broni” dla rodzaju broni
	Item.WeaponKind.BLADE: "SKILL_TRAIT_NEEDS_BLADE",
}


## Najmniejsze i największe obrażenia, jakie `user` zada umiejętnością `skill` (jak Battler.roll_damage).
static func damage_range(user: Battler, skill: Skill) -> Vector2i:
	var power := user.skills.power_of(skill) * DamageRules.power_multiplier(user.power())
	return Vector2i(roundi(user.damage_min() * power), roundi(user.damage_max() * power))


## Czy umiejętność w ogóle zadaje obrażenia (wzmocnienia i leczenie nie mają zakresu).
static func deals_damage(skill: Skill) -> bool:
	return skill.power > 0.0


## Klucze tłumaczeń cech umiejętności w stałej kolejności (żywioł, pancerz, broń).
static func traits(skill: Skill) -> Array[String]:
	var result: Array[String] = []
	if Element.NAMES.has(skill.element):
		result.append(Element.NAMES[skill.element])
	if skill.breaks_guard:
		result.append(TRAIT_BREAKS_GUARD)
	if skill.broken_bonus > 1.0:
		result.append(TRAIT_FINISHER)
	if TRAIT_WEAPON.has(skill.required_weapon):
		result.append(TRAIT_WEAPON[skill.required_weapon])
	return result


## Gotowy napis zakresu obrażeń („Damage 12–16”) albo "", gdy umiejętność nie zadaje obrażeń.
static func damage_text(user: Battler, skill: Skill) -> String:
	if not deals_damage(skill):
		return ""
	var span := damage_range(user, skill)
	return TranslationServer.translate("SKILL_DAMAGE") % [span.x, span.y]


## Gotowy napis cech („Breaks armour, Needs a blade”).
static func traits_text(skill: Skill) -> String:
	var names := PackedStringArray()
	for key in traits(skill):
		names.append(TranslationServer.translate(key))
	if skill.partner:
		names.append(TranslationServer.translate(TRAIT_PARTNER) % [TranslationServer.translate(skill.partner.display_name), skill.partner_sp])
	return TRAIT_SEPARATOR.join(names)
