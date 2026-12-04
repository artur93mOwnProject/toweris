class_name AmbushSpot
extends RefCounted
## Szuka miejsca, w którym potwór z zasadzki wyskoczy przed bohatera: najpierw w kierunku,
## w którym bohater patrzy, potem w pozostałych, coraz dalej (do MAX_DISTANCE kratek).
## Duży potwór (footprint) potrzebuje wolnych wszystkich swoich kratek.

const NONE := Vector2i(-9999, -9999)  ## nie ma wolnego miejsca
const MAX_DISTANCE := 3
const DIRS: Array[Vector2i] = [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]


## `footprint`: kratki potwora względem jego kratki (Grid.centered_footprint).
## `is_free`: funkcja (cell: Vector2i) -> bool; kratka bohatera ma być zajęta.
static func find(hero_cell: Vector2i, facing: Vector2i, footprint: Rect2i, is_free: Callable) -> Vector2i:
	var dirs: Array[Vector2i] = [facing]
	for dir in DIRS:
		if dir != facing:
			dirs.append(dir)
	for distance in range(1, MAX_DISTANCE + 1):
		for dir in dirs:
			var origin := hero_cell + dir * distance
			if _fits(origin, footprint, is_free):
				return origin
	return NONE


## Kierunek (jeden z czterech), w którym trzeba się odwrócić z `from`, żeby patrzeć na `to`.
static func direction(from: Vector2i, to: Vector2i) -> Vector2i:
	var d := to - from
	if absi(d.x) > absi(d.y):
		return Vector2i(signi(d.x), 0)
	return Vector2i(0, signi(d.y)) if d.y != 0 else Vector2i.DOWN


static func _fits(origin: Vector2i, footprint: Rect2i, is_free: Callable) -> bool:
	for y in range(footprint.position.y, footprint.end.y):
		for x in range(footprint.position.x, footprint.end.x):
			if not is_free.call(origin + Vector2i(x, y)):
				return false
	return true
