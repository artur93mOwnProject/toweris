class_name MapLayout
extends RefCounted
## Przeliczenia mapy w pomniejszeniu: rozmiar obrazka, pozycje znaczników, kierunek strzałki przejścia.


## Rozmiar obrazka świata `world` (px) wpisanego w `box` z zachowaniem proporcji; nigdy powiększony.
static func fit(world: Vector2, box: Vector2) -> Vector2:
	var scale := minf(1.0, minf(box.x / world.x, box.y / world.y))
	return (world * scale).round()


## Środek kratek `cells` na obrazku `picture`, odsunięty od brzegu o `inset`, żeby znak się zmieścił.
static func point(cells: Rect2i, world: Vector2, picture: Vector2, inset: float) -> Vector2:
	var center := (Vector2(cells.position) + Vector2(cells.size) / 2.0) * Grid.TILE_SIZE
	return (center * picture / world).round().clamp(Vector2.ONE * inset, picture - Vector2.ONE * inset)


## Strzałka przejścia: na brzegu mapy wskazuje na zewnątrz, w środku (drzwi, schody) w górę.
static func exit_direction(cells: Rect2i, map_size: Vector2i) -> Vector2i:
	if cells.position.y <= 0:
		return Vector2i.UP
	if cells.end.y >= map_size.y:
		return Vector2i.DOWN
	if cells.position.x <= 0:
		return Vector2i.LEFT
	if cells.end.x >= map_size.x:
		return Vector2i.RIGHT
	return Vector2i.UP
