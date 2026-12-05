class_name BattleArena
extends RefCounted
## Rozstawienie walki na mapie: kamera staje w miejscu spotkania (ale nie wychodzi poza mapę), bohater
## podbiega na lewą stronę ekranu (ok. 1/3 szerokości), potwór na prawą (ok. 2/3). Stopy obu stoją trochę
## nad środkiem ekranu, bo dół zajmuje menu-kwiat i karta drużyny. Wszystko w pikselach mapy.

const SPREAD := 80.0  ## odległość każdej postaci od środka areny (1/3 ekranu 480 px na stronę = 80)
const STAGE_RISE := 4.0  ## linia stóp tyle pikseli nad środkiem ekranu

var center: Vector2  ## środek kamery
var hero_spot: Vector2  ## stopy bohatera
var monster_spot: Vector2  ## stopy potwora


## `map`: prostokąt mapy w pikselach, `view`: rozmiar ekranu.
static func layout(hero_pos: Vector2, monster_pos: Vector2, map: Rect2, view: Vector2) -> BattleArena:
	var arena := BattleArena.new()
	arena.center = _clamp_to_map((hero_pos + monster_pos) / 2.0, map, view).round()
	var stage := arena.center + Vector2.UP * STAGE_RISE
	arena.hero_spot = stage + Vector2.LEFT * SPREAD
	arena.monster_spot = stage + Vector2.RIGHT * SPREAD
	return arena


## Środek kamery tak, żeby ekran nie wyszedł poza mapę (mapa węższa niż ekran: jej środek).
static func _clamp_to_map(point: Vector2, map: Rect2, view: Vector2) -> Vector2:
	var half := view / 2.0
	var result := point
	for axis in 2:
		var low := map.position[axis] + half[axis]
		var high := map.end[axis] - half[axis]
		result[axis] = (low + high) / 2.0 if low > high else clampf(point[axis], low, high)
	return result
