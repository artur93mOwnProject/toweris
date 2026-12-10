class_name GearSlotGrid
extends RefCounted
## Ramki na ekwipunek rozłożone wokół konturu postaci (jak w Diablo) i kursor, który skacze między nimi
## strzałkami do najbliższej ramki w danym kierunku. Siatka 3x3: kolumny lewa, środek, prawa;
## wiersze głowa, tułów, dół (rękawice i buty w jednym rzędzie jak w Diablo).

const COLUMNS := 3
const ROWS := 3
const ACROSS_WEIGHT := 2  ## krok w poprzek kierunku liczy się jak dwa kroki wzdłuż
const CELLS: Dictionary[int, Vector2i] = {  ## Item.Slot -> komórka siatki
	Item.Slot.HELMET: Vector2i(1, 0),
	Item.Slot.AMULET: Vector2i(2, 0),
	Item.Slot.WEAPON: Vector2i(0, 1),
	Item.Slot.ARMOR: Vector2i(1, 1),
	Item.Slot.SHIELD: Vector2i(2, 1),
	Item.Slot.GLOVES: Vector2i(0, 2),
	Item.Slot.BOOTS: Vector2i(1, 2),
}

var current := Item.Slot.WEAPON


static func cell_of(slot: Item.Slot) -> Vector2i:
	return CELLS[slot]


## Przesuwa kursor w kierunku `direction` (np. Vector2i.LEFT) na najbliższą ramkę; false = tam nic nie ma.
## Najbliższa = najmniejsza odległość wzdłuż kierunku plus ACROSS_WEIGHT za każdy krok w poprzek.
func move(direction: Vector2i) -> bool:
	var from := cell_of(current)
	var best := Item.Slot.NONE
	var best_score := (COLUMNS + ROWS) * ACROSS_WEIGHT
	for slot: int in CELLS:
		var offset := CELLS[slot] - from
		var along := offset.x * direction.x + offset.y * direction.y
		if along <= 0:
			continue
		var across := absi(offset.x * direction.y) + absi(offset.y * direction.x)
		var score := along + across * ACROSS_WEIGHT
		if score < best_score:
			best_score = score
			best = slot as Item.Slot
	if best == Item.Slot.NONE:
		return false
	current = best
	return true
