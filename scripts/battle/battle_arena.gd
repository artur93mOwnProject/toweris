class_name BattleArena
extends RefCounted
## Rozstawienie walki na mapie: kamera staje w pobliżu spotkania (nie wychodzi poza mapę), drużyna stoi po
## lewej stronie ekranu (pierwszy bohater ok. 1/3 szerokości), potwory po prawej (pierwszy ok. 2/3), reszta
## w lekkim skosie za nimi (FORMATION). Wszyscy stoją na środkach kratek, po których da się chodzić (nie w
## wodzie ani w ścianie): arena przesuwa się o kilka kratek, aż każdy ma takie miejsce. Drzewa i obiekty
## w polu walki (field) znikają na czas walki (ArenaCover), więc arena nie musi ich omijać.

const SPREAD := 80.0  ## odległość pierwszych walczących od środka areny (1/3 ekranu 480 px na stronę = 80)
const STAGE_RISE := 4.0  ## linia stóp tyle pikseli nad środkiem ekranu (dół zajmuje kwiat i karta drużyny)
const SEARCH := 6  ## jak daleko (w kratkach) arena może się przesunąć od miejsca spotkania
const BODY_HEIGHT := 40.0  ## postać sięga tyle pikseli nad stopy (pole walki obejmuje całe sylwetki)
## Szyk strony walki w kratkach, od pierwszego: x w głąb własnej strony, y w dół ekranu. Kolejni stoją 3 kratki
## w głąb, żeby ich znaczniki (ikony, nazwa, pasek) nie wchodziły na sylwetki stojących z przodu.
const FORMATION: Array[Vector2i] = [Vector2i(0, 0), Vector2i(3, -2), Vector2i(3, 2), Vector2i(6, 0)]

var center: Vector2  ## środek kamery
var hero_spots: Array[Vector2] = []  ## stopy bohaterów (środki kratek), kolejno jak w drużynie
var monster_spots: Array[Vector2] = []  ## stopy potworów


## `heroes`/`monsters`: ilu walczy po każdej stronie (najwyżej FORMATION.size()), `map`: prostokąt mapy
## w pikselach, `view`: rozmiar ekranu, `can_stand`: (cell: Vector2i) -> bool (pusty = wszędzie można).
static func layout(hero_pos: Vector2, monster_pos: Vector2, map: Rect2, view: Vector2, can_stand := Callable(),
		heroes := 1, monsters := 1) -> BattleArena:
	var base := (hero_pos + monster_pos) / 2.0
	var first: BattleArena = null
	for offset in _offsets():
		var arena := _at(base + Vector2(offset * Grid.TILE_SIZE), map, view, heroes, monsters)
		if first == null:
			first = arena
		if not can_stand.is_valid() or arena._all_stand(can_stand):
			return arena
	return first


## Pole walki: prostokąt obejmujący wszystkie sylwetki i drogę doskoku między stronami (piksele mapy).
func field() -> Rect2:
	var rect := Rect2(hero_spots[0], Vector2.ZERO)
	for spot in hero_spots + monster_spots:
		rect = rect.expand(spot)
	return rect.grow_individual(Grid.TILE_SIZE, BODY_HEIGHT, Grid.TILE_SIZE, Grid.TILE_SIZE)


func _all_stand(can_stand: Callable) -> bool:
	return (hero_spots + monster_spots).all(func(spot: Vector2) -> bool: return can_stand.call(Grid.to_cell(spot)))


## Arena z linią stóp w okolicy punktu `point`; stopy na środkach kratek.
static func _at(point: Vector2, map: Rect2, view: Vector2, heroes: int, monsters: int) -> BattleArena:
	var arena := BattleArena.new()
	arena.center = _clamp_to_map(point, map, view).round()
	var stage := arena.center + Vector2.UP * STAGE_RISE
	var hero_cell := Grid.to_cell(stage + Vector2.LEFT * SPREAD)
	var monster_cell := Grid.to_cell(stage + Vector2.RIGHT * SPREAD)
	for i in heroes:
		arena.hero_spots.append(Grid.to_position(hero_cell + Vector2i(-FORMATION[i].x, FORMATION[i].y)))
	for i in monsters:
		arena.monster_spots.append(Grid.to_position(monster_cell + FORMATION[i]))
	return arena


## Przesunięcia areny w kratkach, od najbliższych (przy równej odległości najpierw w pionie).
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
