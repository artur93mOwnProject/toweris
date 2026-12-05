class_name Petal
extends RefCounted
## Płatki kwiatu umiejętności (kanon: Ostrze, Tarcza, Żywioł, Źródło, Wiatr). W walce każdy płatek to
## grupa działań w menu-kwiecie (FlowerMenu); umiejętność należy do jednego płatka (Skill.petal).

enum Kind { BLADE, SHIELD, ELEMENT, SOURCE, WIND }

## Kolejność na kwiecie zgodnie z ruchem wskazówek zegara, od góry.
const ORDER: Array[Kind] = [Kind.BLADE, Kind.SHIELD, Kind.ELEMENT, Kind.SOURCE, Kind.WIND]
const NAMES := {  ## klucze tłumaczeń
	Kind.BLADE: "PETAL_BLADE",
	Kind.SHIELD: "PETAL_SHIELD",
	Kind.ELEMENT: "PETAL_ELEMENT",
	Kind.SOURCE: "PETAL_SOURCE",
	Kind.WIND: "PETAL_WIND",
}
const COLORS := {  ## barwa otwartego płatka (jak płatki w logo)
	Kind.BLADE: Color("e8504a"),
	Kind.SHIELD: Color("4f8fe0"),
	Kind.ELEMENT: Color("f0a030"),
	Kind.SOURCE: Color("5cc46a"),
	Kind.WIND: Color("a7e3e8"),
}
