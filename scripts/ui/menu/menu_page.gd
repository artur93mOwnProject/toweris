class_name MenuPage
extends Control
## Treść jednej zakładki menu. Menu ustawia jej rozmiar i przekazuje wejście; zakładka mówi, co zużyła,
## i podaje podpowiedź klawiszy.


## Obsługuje klawisz; false = zakładka go nie używa (Q/E, M i Esc obsłuży menu).
func handle(_event: InputEvent) -> bool:
	return false


## Czy otwarta jest lista lub pytanie wewnątrz zakładki: wtedy Q, E i M nie działają, a Esc cofa.
func is_busy() -> bool:
	return false


func hint() -> String:
	return ControlNames.fill(tr("MENU_HINT"))
