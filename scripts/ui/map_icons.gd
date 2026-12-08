class_name MapIcons
extends RefCounted
## Piksele znaków na mapie (bohater, przejście); cele rysuje się kształtami QuestMarkerArt.

const HERO := [
	"..###..",
	".#####.",
	".#####.",
	".#####.",
	"..###..",
	"...#...",
]
const WAY_UP := [
	"...#...",
	"..###..",
	".#####.",
	"#######",
	"..###..",
	"..###..",
]


static func hero() -> Array[Vector2i]:
	return _pixels(HERO)


## Strzałka przejścia obrócona w `direction`.
static func way(direction: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for p in _pixels(WAY_UP):
		match direction:
			Vector2i.DOWN:
				result.append(Vector2i(p.x, WAY_UP.size() - 1 - p.y))
			Vector2i.LEFT:
				result.append(Vector2i(p.y, p.x))
			Vector2i.RIGHT:
				result.append(Vector2i(WAY_UP.size() - 1 - p.y, p.x))
			_:
				result.append(p)
	return result


## Rozmiar kształtu w pikselach.
static func size_of(shape: Array[Vector2i]) -> Vector2i:
	var size := Vector2i.ZERO
	for p in shape:
		size = size.max(p + Vector2i.ONE)
	return size


static func _pixels(rows: Array) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for y in rows.size():
		for x in (rows[y] as String).length():
			if rows[y][x] == "#":
				result.append(Vector2i(x, y))
	return result
