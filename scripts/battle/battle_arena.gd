class_name BattleArena
extends RefCounted
## Gdzie na mapie toczy się walka. Nikt nie staje na ścianie, w wodzie ani za ścianą: każdy ma kratkę, do której
## bohater doszedłby z miejsca spotkania, a między stronami jest wolna droga na doskok. Spośród ustawień
## (BattleFormation: poziomo albo pionowo) i miejsc w pobliżu wygrywa najbliższe i najwygodniejsze; gdy żadne
## się nie mieści (ciasny kąt), walczący stają na najbliższych wolnych kratkach. Kamera nie wychodzi poza mapę.

const SEARCH := 8  ## jak daleko (w kratkach) arena może się przesunąć od miejsca spotkania
const REACH := 18  ## tak daleko od bohatera sprawdzamy, dokąd da się dojść
const BODY_HEIGHT := 40.0  ## postać sięga tyle pikseli nad stopy (pole walki obejmuje całe sylwetki)
const LINE_STEP := 4.0  ## co tyle pikseli sprawdzamy, czy droga doskoku nie przecina ściany
## Gdzie na ekranie wolno trzymać stopy: pod komunikatami, nad kwiatem i kartą drużyny.
const SCREEN_TOP := 90.0
const SCREEN_BOTTOM := 172.0
const SCREEN_LOW := 206.0  ## tak nisko tylko obok kwiatu i przed kartą drużyny
const SCREEN_SIDE := 20.0
const FLOWER_HALF := 50.0
const CRAMPED := 3.0  ## tyle kratek dalej warto poszukać miejsca, gdzie grafika nikogo nie zachodzi na ścianę
const BODY_CELLS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP]  ## kratki, na które zachodzi sylwetka
const SPARE := 2  ## odstęp walczących przy ustawieniu awaryjnym (kratki)

var center: Vector2  ## środek kamery
var vertical := false  ## drużyna na dole, potwory na górze
var hero_spots: Array[Vector2] = []  ## stopy bohaterów (środki kratek), kolejno jak w drużynie
var monster_spots: Array[Vector2] = []  ## stopy potworów


## `heroes`/`monsters`: ilu walczy po każdej stronie (najwyżej 4), `map`: prostokąt mapy w pikselach,
## `view`: rozmiar ekranu, `can_stand`: (cell: Vector2i) -> bool (pusty = wszędzie można).
static func layout(hero_pos: Vector2, monster_pos: Vector2, map: Rect2, view: Vector2, can_stand := Callable(),
		heroes := 1, monsters := 1) -> BattleArena:
	var middle := (hero_pos + monster_pos) / 2.0
	var formations := BattleFormation.all()
	var plain := _build(formations[0], _clamp_to_map(middle, map, view), Vector2i.ZERO, map, view, heroes, monsters)
	if not can_stand.is_valid():
		return plain
	var hero_cell := Grid.to_cell(hero_pos)
	var near := Rect2i(hero_cell, Vector2i.ONE).grow(REACH)
	var open := MapReach.reachable(hero_cell, near, can_stand)
	var offsets := _offsets()
	var best: BattleArena = null
	var best_cost := INF
	for formation in formations:
		var base := _clamp_to_map(middle - formation.aim(), map, view)
		for offset in offsets:
			var cost := formation.cost + Vector2(offset).length()
			if cost >= best_cost:
				break  # dalsze przesunięcia tylko drożeją
			var arena := _build(formation, base, offset, map, view, heroes, monsters)
			if arena._all_stand(open) and arena._on_screen(view) and arena._clear_way(open):
				var roomy := arena._has_elbow_room(open)
				if roomy or cost + CRAMPED < best_cost:
					best = arena
					best_cost = cost if roomy else cost + CRAMPED
				if roomy:
					break
	if best:
		return best
	return _squeeze(open, hero_pos, monster_pos, map, view, heroes, monsters, plain)


## Pole walki: prostokąt obejmujący wszystkie sylwetki i drogę doskoku między stronami (piksele mapy).
func field() -> Rect2:
	var rect := Rect2(hero_spots[0], Vector2.ZERO)
	for spot in hero_spots + monster_spots:
		rect = rect.expand(spot)
	return rect.grow_individual(Grid.TILE_SIZE, BODY_HEIGHT, Grid.TILE_SIZE, Grid.TILE_SIZE)


## W którą stronę patrzą bohaterowie (na potwory).
func hero_facing() -> Vector2i:
	if vertical:
		return Vector2i.UP if monster_spots[0].y <= hero_spots[0].y else Vector2i.DOWN
	return Vector2i.RIGHT if monster_spots[0].x >= hero_spots[0].x else Vector2i.LEFT


static func _build(formation: BattleFormation, base: Vector2, offset: Vector2i, map: Rect2, view: Vector2,
		heroes: int, monsters: int) -> BattleArena:
	var arena := BattleArena.new()
	arena.vertical = formation.vertical
	var point := base + Vector2(offset * Grid.TILE_SIZE)
	arena.center = _clamp_to_map(point, map, view).round()
	var front := formation.front_cell(point.round() + formation.aim())
	for i in heroes:
		arena.hero_spots.append(Grid.to_position(formation.hero_cell(front, i)))
	for i in monsters:
		arena.monster_spots.append(Grid.to_position(formation.monster_cell(front, i)))
	return arena


func _all_stand(open: Dictionary) -> bool:
	return (hero_spots + monster_spots).all(func(spot: Vector2) -> bool: return open.has(Grid.to_cell(spot)))


## Czy nikt nie stoi tuż przy ścianie (jego grafika by na nią zaszła).
func _has_elbow_room(open: Dictionary) -> bool:
	for spot in hero_spots + monster_spots:
		var cell := Grid.to_cell(spot)
		if not BODY_CELLS.all(func(side: Vector2i) -> bool: return open.has(cell + side)):
			return false
	return true


func _on_screen(view: Vector2) -> bool:
	var corner := center - view / 2.0
	for spot in hero_spots + monster_spots:
		var at := spot - corner
		var beside_flower := absf(at.x - view.x / 2.0) > FLOWER_HALF
		if at.x < SCREEN_SIDE or at.x > view.x - SCREEN_SIDE or at.y < SCREEN_TOP \
				or at.y > (SCREEN_LOW if beside_flower else SCREEN_BOTTOM):
			return false
	return true


## Każdy może doskoczyć do każdego przeciwnika bez przechodzenia przez ścianę.
func _clear_way(open: Dictionary) -> bool:
	for from in hero_spots:
		for to in monster_spots:
			var steps := ceili(from.distance_to(to) / LINE_STEP)
			for i in steps + 1:
				if not open.has(Grid.to_cell(from.lerp(to, float(i) / steps))):
					return false
	return true


## Ciasny kąt: każdy na najbliższej wolnej kratce swojej strony, w miarę możności nie ramię w ramię.
static func _squeeze(open: Dictionary, hero_pos: Vector2, monster_pos: Vector2, map: Rect2, view: Vector2,
		heroes: int, monsters: int, plain: BattleArena) -> BattleArena:
	if open.size() < heroes + monsters:
		return plain  # nie ma tylu kratek na całej okolicy
	var arena := BattleArena.new()
	var taken: Array[Vector2i] = []
	for i in heroes:
		arena.hero_spots.append(_take_nearest(open, hero_pos, taken))
	for i in monsters:
		arena.monster_spots.append(_take_nearest(open, monster_pos, taken))
	var gap := arena.monster_spots[0] - arena.hero_spots[0]
	arena.vertical = absf(gap.y) > absf(gap.x)
	arena.center = _clamp_to_map((arena.hero_spots[0] + arena.monster_spots[0]) / 2.0, map, view).round()
	return arena


static func _take_nearest(open: Dictionary, point: Vector2, taken: Array[Vector2i]) -> Vector2:
	var best := Vector2i.ZERO
	var best_score := INF
	for cell: Vector2i in open:
		if taken.has(cell):
			continue
		var crowd := taken.any(func(c: Vector2i) -> bool: return maxi(absi(c.x - cell.x), absi(c.y - cell.y)) < SPARE)
		var score := Grid.to_position(cell).distance_to(point) + (REACH * Grid.TILE_SIZE if crowd else 0)
		if score < best_score:
			best = cell
			best_score = score
	taken.append(best)
	return Grid.to_position(best)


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
