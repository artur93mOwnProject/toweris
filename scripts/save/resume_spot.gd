class_name ResumeSpot
extends RefCounted
## Gdzie postawić bohatera po wczytaniu gry. Zwykle dokładnie tam, gdzie stał; gdy na jego kratce stoi teraz
## potwór, na najbliższej wolnej, do której da się dojść. Gdy mapa się zmieniła i kratka jest zajęta
## (np. drzewo) albo poza mapą: NONE, czyli miejsce startu ze sceny.

const NONE := Vector2i(-1, -1)
const REACH := 4  ## najdalej tyle kroków od zapisanej kratki
const DIRS: Array[Vector2i] = [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]


## `can_enter` i `is_taken`: funkcje (cell: Vector2i) -> bool: czy da się tam stać, czy stoi tam potwór.
static func find(saved: Vector2i, can_enter: Callable, is_taken: Callable) -> Vector2i:
	if not can_enter.call(saved):
		return NONE
	var seen: Array[Vector2i] = [saved]
	var edge: Array[Vector2i] = [saved]
	for step in REACH + 1:
		var next: Array[Vector2i] = []
		for cell in edge:
			if not is_taken.call(cell):
				return cell
			for dir in DIRS:
				if not seen.has(cell + dir) and can_enter.call(cell + dir):
					seen.append(cell + dir)
					next.append(cell + dir)
		edge = next
	return NONE
