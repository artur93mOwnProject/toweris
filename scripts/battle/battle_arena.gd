class_name BattleArena
extends RefCounted
## Rozstawienie walki na mapie: kamera staje w pobliżu spotkania (nie wychodzi poza mapę), bohater
## podbiega na lewą stronę ekranu (ok. 1/3 szerokości), potwór na prawą (ok. 2/3). Obaj stoją na środkach
## wolnych kratek (nie na drzewie): arena przesuwa się o kilka kratek, aż znajdzie miejsce. Najpierw szuka
## czystej areny (wolna droga między walczącymi i dwa rzędy pod nią, bo z nich rosną korony drzew, które by
## zasłoniły walkę), potem samej wolnej drogi (doskok nie przez drzewa), na końcu wolnych kratek pod stopami. Stopy stoją trochę nad środkiem ekranu, bo dół zajmuje kwiat i karta drużyny.

const SPREAD := 80.0  ## odległość każdej postaci od środka areny (1/3 ekranu 480 px na stronę = 80)
const STAGE_RISE := 4.0  ## linia stóp tyle pikseli nad środkiem ekranu
const SEARCH := 6  ## jak daleko (w kratkach) arena może się przesunąć od miejsca spotkania
const CLEAR_ROWS_BELOW := 2  ## czysta arena: tyle rzędów pod linią stóp bez drzew (korony sięgają w górę)

var center: Vector2  ## środek kamery
var hero_spot: Vector2  ## stopy bohatera (środek kratki)
var monster_spot: Vector2  ## stopy potwora (środek kratki)


## `map`: prostokąt mapy w pikselach, `view`: rozmiar ekranu, `is_free`: (cell: Vector2i) -> bool,
## czy na kratce można stanąć (pusty = wszędzie można).
static func layout(hero_pos: Vector2, monster_pos: Vector2, map: Rect2, view: Vector2, is_free := Callable()) -> BattleArena:
	var base := (hero_pos + monster_pos) / 2.0
	var candidates: Array[BattleArena] = []
	for offset in _offsets():
		candidates.append(_at(base + Vector2(offset * Grid.TILE_SIZE), map, view))
	if not is_free.is_valid():
		return candidates[0]
	for rows_below in [CLEAR_ROWS_BELOW, 0]:
		for arena in candidates:
			if arena._band_free(is_free, rows_below):
				return arena
	for arena in candidates:
		if arena._feet_free(is_free):
			return arena
	return candidates[0]


## Kratki, które walczący zajmują i przez które biegną (od bohatera do potwora).
func path_cells() -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var from := Grid.to_cell(hero_spot)
	var to := Grid.to_cell(monster_spot)
	for x in range(from.x, to.x + 1):
		result.append(Vector2i(x, from.y))
	return result


func _feet_free(is_free: Callable) -> bool:
	return is_free.call(Grid.to_cell(hero_spot)) and is_free.call(Grid.to_cell(monster_spot))


## Wolna droga między walczącymi i `rows_below` rzędów pod nią.
func _band_free(is_free: Callable, rows_below: int) -> bool:
	for row in rows_below + 1:
		if not path_cells().all(func(c: Vector2i) -> bool: return is_free.call(c + Vector2i(0, row))):
			return false
	return true


## Arena z linią stóp w okolicy punktu `point`; stopy na środkach kratek.
static func _at(point: Vector2, map: Rect2, view: Vector2) -> BattleArena:
	var arena := BattleArena.new()
	arena.center = _clamp_to_map(point, map, view).round()
	var stage := arena.center + Vector2.UP * STAGE_RISE
	arena.hero_spot = Grid.to_position(Grid.to_cell(stage + Vector2.LEFT * SPREAD))
	arena.monster_spot = Grid.to_position(Grid.to_cell(stage + Vector2.RIGHT * SPREAD))
	return arena


## Przesunięcia areny w kratkach, od najbliższych (najpierw w pionie, bo poziomo kamera mało się rusza).
static func _offsets() -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for y in range(-SEARCH, SEARCH + 1):
		for x in range(-SEARCH, SEARCH + 1):
			result.append(Vector2i(x, y))
	result.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var da := a.length_squared()
		var db := b.length_squared()
		return da < db or (da == db and absi(a.x) < absi(b.x)))
	return result


## Środek kamery tak, żeby ekran nie wyszedł poza mapę (mapa węższa niż ekran: jej środek).
static func _clamp_to_map(point: Vector2, map: Rect2, view: Vector2) -> Vector2:
	var half := view / 2.0
	var result := point
	for axis in 2:
		var low := map.position[axis] + half[axis]
		var high := map.end[axis] - half[axis]
		result[axis] = (low + high) / 2.0 if low > high else clampf(point[axis], low, high)
	return result
