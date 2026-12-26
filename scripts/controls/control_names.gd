class_name ControlNames
extends RefCounted
## Nazwy przycisków w podpowiedziach. Teksty w locale/translations.csv mają znaczniki, np. „{accept}: wybierz”,
## a tu zamieniają się na klawisz albo przycisk pada, zależnie od tego, czego gracz użył ostatnio.
## Nazwy pada są jak na padzie Xbox [?].

const KEYBOARD := {
	"accept": "Enter", "cancel": "Esc", "tabs": "Q/E", "tab_prev": "Q", "tab_next": "E", "flee": "Q+E", "map": "M",
	"crux": "C", "spark": "V", "crux_spark": "C / V", "rank": "R", "party": "Z/C", "battles": "B", "speed": "F",
	"move": "KEY_MOVE", "slow": "Shift", "screen": "F11",
}
const PAD := {
	"accept": "A", "cancel": "B", "tabs": "LB/RB", "tab_prev": "LB", "tab_next": "RB", "flee": "LB+RB", "map": "Back",
	"crux": "Y", "spark": "RT", "crux_spark": "Y / RT", "rank": "X", "party": "X/Y", "battles": "Y", "speed": "X",
	"move": "PAD_MOVE", "slow": "LT", "screen": "-",
}

static var pad := false  ## ustawia autoload Controls


static func fill(text: String) -> String:
	return text.format(PAD if pad else KEYBOARD)
