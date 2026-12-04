class_name Grid
extends RefCounted
## Siatka mapy: przeliczanie kratek na piksele, kształty zajmowanych kratek (footprint)
## i sprawdzanie, czy na kratkę da się wejść. Wspólne dla bohatera, potworów i obiektów.

const TILE_SIZE := 16


## Kratka, na której leży punkt (w pikselach).
static func to_cell(pos: Vector2) -> Vector2i:
	return Vector2i((pos / TILE_SIZE).floor())


## Środek kratki w pikselach.
static func to_position(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE_SIZE) + Vector2.ONE * TILE_SIZE / 2.0


## Footprint wyśrodkowany w poziomie i rosnący w górę od kratki obiektu
## (szerokość nieparzysta): np. 3×2 → kratki x od -1 do 1, y od -1 do 0.
static func centered_footprint(size: Vector2i) -> Rect2i:
	var half := (size.x - 1) / 2
	return Rect2i(-half, -(size.y - 1), size.x, size.y)


## Czy obiekt stojący na `origin` z footprintem `footprint` (względnym) zajmuje kratkę `c`.
static func covers(origin: Vector2i, footprint: Rect2i, c: Vector2i) -> bool:
	return footprint.has_point(c - origin)


## Czy na kratkę można wejść: jest podłoże, nie ma przeszkody z kafelków ani obiektu z grupy „blockers”.
static func is_walkable(tree: SceneTree, ground: TileMapLayer, obstacles: TileMapLayer, c: Vector2i) -> bool:
	if ground == null or ground.get_cell_source_id(c) == -1:
		return false
	if obstacles and obstacles.get_cell_source_id(c) != -1:
		return false
	for blocker in tree.get_nodes_in_group("blockers"):
		if blocker.blocks(c):
			return false
	return true
