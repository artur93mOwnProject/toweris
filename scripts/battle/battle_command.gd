class_name BattleCommand
extends RefCounted
## Komendy walki: płatki dużego kwiatu na dole ekranu (FlowerMenu). Umiejętności otwierają drugi kwiat
## z płatkami umiejętności (Petal), Przedmioty otwierają ekwipunek.

enum Kind { ATTACK, SKILLS, DEFEND, ITEMS, FLEE }

## Kolejność na kwiecie zgodnie z ruchem wskazówek zegara, od góry (Atak na górze, od niego startuje wybór).
const ORDER: Array[Kind] = [Kind.ATTACK, Kind.SKILLS, Kind.DEFEND, Kind.ITEMS, Kind.FLEE]
const NAMES := {  ## klucze tłumaczeń
	Kind.ATTACK: "CMD_ATTACK",
	Kind.SKILLS: "CMD_SKILL",
	Kind.DEFEND: "CMD_DEFEND",
	Kind.ITEMS: "CMD_ITEMS",
	Kind.FLEE: "CMD_FLEE",
}
const COLORS := {
	Kind.ATTACK: Color("e8504a"),
	Kind.SKILLS: Color("b070e0"),
	Kind.DEFEND: Color("4f8fe0"),
	Kind.ITEMS: Color("f0a030"),
	Kind.FLEE: Color("a7e3e8"),
}
## Podpowiedź, gdy płatek jest zamknięty (pąk).
const CLOSED_TEXT := {
	Kind.SKILLS: "CMD_SKILLS_NONE",
	Kind.ITEMS: "CMD_ITEMS_NONE",
	Kind.FLEE: "CMD_FLEE_BLOCKED",
}
