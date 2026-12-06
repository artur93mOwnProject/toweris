class_name Petal
extends RefCounted
## Płatki kwiatu umiejętności to role (kanon): Ostrze (atak), Tarcza (obrona), Źródło (leczenie, wzmocnienia,
## aury), Cierń (klątwy, osłabienia), Korzeń (przywołania, pułapki, kontrola pola). Żywioł nie jest płatkiem,
## tylko cechą umiejętności (Skill.element). Umiejętność należy do jednego płatka (Skill.petal).

enum Kind { BLADE, SHIELD, SOURCE, THORN, ROOT }

## Kolejność na kwiecie zgodnie z ruchem wskazówek zegara, od góry.
const ORDER: Array[Kind] = [Kind.BLADE, Kind.SHIELD, Kind.SOURCE, Kind.THORN, Kind.ROOT]
const NAMES := {  ## klucze tłumaczeń
	Kind.BLADE: "PETAL_BLADE",
	Kind.SHIELD: "PETAL_SHIELD",
	Kind.SOURCE: "PETAL_SOURCE",
	Kind.THORN: "PETAL_THORN",
	Kind.ROOT: "PETAL_ROOT",
}
const COLORS := {  ## barwa otwartego płatka (jak płatki w logo)
	Kind.BLADE: Color("e8504a"),
	Kind.SHIELD: Color("4f8fe0"),
	Kind.SOURCE: Color("5cc46a"),
	Kind.THORN: Color("a65cc8"),
	Kind.ROOT: Color("b07a45"),
}
