class_name RoomLayout
extends RefCounted
## Pokój namalowany w PixelLab (create_room) na siatce gry 16 px. Obraz pokoju leży na mapie od (0, 0),
## więc piksele obrazu to piksele mapy. Podłoga to kratki w całości na polu „walkable” z PixelLab,
## reszta obrazu to ściany. Mebel (wycięty z obrazu) staje na dolnej kratce swojego footprintu:
## bohater nad nią jest rysowany za meblem, pod nią przed meblem.


## Kratki leżące w całości w prostokącie pikseli `rect_px`.
static func cells_inside(rect_px: Rect2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var first := Vector2i(ceili(rect_px.position.x / float(Grid.TILE_SIZE)), ceili(rect_px.position.y / float(Grid.TILE_SIZE)))
	var last := Vector2i(rect_px.end.x / Grid.TILE_SIZE, rect_px.end.y / Grid.TILE_SIZE)  # bez tej kratki
	for y in range(first.y, last.y):
		for x in range(first.x, last.x):
			cells.append(Vector2i(x, y))
	return cells


## Kratka mebla o footprincie `cells` (kratki mapy): lewa dolna kratka footprintu.
static func piece_cell(cells: Rect2i) -> Vector2i:
	return Vector2i(cells.position.x, cells.end.y - 1)


## Footprint mebla względem jego kratki (MapObject.footprint).
static func piece_footprint(cells: Rect2i) -> Rect2i:
	return Rect2i(cells.position - piece_cell(cells), cells.size)


## Przesunięcie grafiki mebla (lewy górny róg `top_left_px` w pikselach mapy) względem środka jego kratki.
static func sprite_offset(top_left_px: Vector2i, cell: Vector2i) -> Vector2:
	return Vector2(top_left_px) - Grid.to_position(cell)


## Kratki prostokąta `area` (kratki mapy) bez kratek `keep` – np. otwór schodów bez stopnia, na który się wchodzi.
static func cells_except(area: Rect2i, keep: Rect2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			if not keep.has_point(Vector2i(x, y)):
				cells.append(Vector2i(x, y))
	return cells
