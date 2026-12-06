class_name BattleCommand
extends RefCounted
## Komendy walki: płatki dużego kwiatu na dole ekranu (FlowerMenu). Umiejętności otwierają listę obok kwiatu,
## Ekwipunek ekran zmiany broni. Ucieczka nie ma płatka: przytrzymanie dwóch przycisków (FleeHold).

enum Kind { ATTACK, SKILLS, DEFEND, ITEMS, EQUIP }

## Kolejność na kwiecie zgodnie z ruchem wskazówek zegara, od góry (Atak na górze, od niego startuje wybór).
const ORDER: Array[Kind] = [Kind.ATTACK, Kind.SKILLS, Kind.DEFEND, Kind.ITEMS, Kind.EQUIP]
const NAMES := {  ## klucze tłumaczeń
	Kind.ATTACK: "CMD_ATTACK",
	Kind.SKILLS: "CMD_SKILL",
	Kind.DEFEND: "CMD_DEFEND",
	Kind.ITEMS: "CMD_ITEMS",
	Kind.EQUIP: "CMD_EQUIP",
}

## Podpowiedź, gdy płatek jest niedostępny (przygaszony).
const CLOSED_TEXT := {
	Kind.SKILLS: "CMD_SKILLS_NONE",
	Kind.ITEMS: "CMD_ITEMS_NONE",
	Kind.EQUIP: "CMD_EQUIP_NONE",
}
