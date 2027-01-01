class_name SkillCheck
extends RefCounted
## Czy postać może teraz użyć umiejętności: wystarczy SP i ma założoną wymaganą broń.

enum Missing { NONE, SP, WEAPON, PARTNER, PARTNER_SP, MARK }  ## trzy ostatnie: wspólna technika (DuoStrike)


static func missing(skill: Skill, sp: int, weapon_kind: Item.WeaponKind) -> Missing:
	if skill.required_weapon != Item.WeaponKind.NONE and weapon_kind != skill.required_weapon:
		return Missing.WEAPON
	if sp < skill.sp_cost:
		return Missing.SP
	return Missing.NONE
