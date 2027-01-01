class_name Doorway
extends RefCounted
## Podwójne drzwi (przejście 2×1) leżą na styku dwóch kratek, więc postać idąca po jednej z nich byłaby
## połową ciała w futrynie. Na progu i tuż przed nim rysujemy ją przesuniętą na środek drzwi.

const WIDTH := Vector2i(2, 1)


## O ile pikseli w poziomie przesunąć postać wchodzącą na `cell` przy drzwiach `door` (kratki przejścia).
## Przed progiem tylko przy kroku w pionie (`vertical`), żeby idący bokiem obok drzwi nie przeskakiwał.
static func shift(door: Rect2i, cell: Vector2i, vertical := true) -> int:
	var rows := absi(cell.y - door.position.y)
	if door.size != WIDTH or cell.x < door.position.x or cell.x >= door.end.x or rows > (1 if vertical else 0):
		return 0
	@warning_ignore("integer_division")
	var half := Grid.TILE_SIZE / 2
	return half if cell.x == door.position.x else -half


## To samo dla wszystkich przejść na mapie.
static func shift_on_map(tree: SceneTree, cell: Vector2i, vertical := true) -> int:
	for exit: MapExit in tree.get_nodes_in_group("map_exits"):
		var result := shift(Rect2i(exit.cell + exit.area.position, exit.area.size), cell, vertical)
		if result != 0:
			return result
	return 0
