class_name BattleSound
extends RefCounted
## Który efekt dźwiękowy pasuje do tego, co stało się w walce (nazwy plików z assets/audio/effects/).


## Dźwięk trafienia; `kind` to rysunek trafienia (cięcie „slash” albo iskra).
static func of_strike(hit: StrikeResult, kind: StringName) -> StringName:
	if hit.broke_guard:
		return &"shatter"
	if hit.critical:
		return &"critical"
	if hit.element == Element.Kind.FIRE:
		return &"fire"
	return &"slash" if kind == &"slash" else &"hit"


## Dźwięk na początku działania: z danych umiejętności albo zamach.
static func of_action(skill: Skill) -> StringName:
	return StringName(skill.sound) if skill and not skill.sound.is_empty() else &"swing"
