class_name TerrainShape
extends RefCounted
## Nieregularne kształty terenu mapy świata: zbiory wierzchołków siatki (klucze słownika), z których
## WangPatterns dobiera kafelki. Brzegi faluje szum, więc nic nie wychodzi prostokątne.

const WHOLE_WORLD := Rect2i(-1024, -1024, 2048, 2048)
const MAX_PASSES := 40  ## zabezpieczenie: wygładzanie zawsze się kończy


## Owal o środku `center` i półosiach `radius` z brzegiem pofalowanym szumem (`amount` = część promienia).
static func blob(center: Vector2, radius: Vector2, noise: FastNoiseLite, amount: float, bounds: Rect2i) -> Dictionary:
	var cells := {}
	var reach := radius * (1.0 + amount)
	var area := Rect2i(Vector2i((center - reach).floor()), Vector2i((reach * 2.0).ceil()) + Vector2i.ONE).intersection(bounds)
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var distance := ((Vector2(x, y) - center) / radius).length()
			if distance <= 1.0 + noise.get_noise_2d(x, y) * 2.0 * amount:
				cells[Vector2i(x, y)] = true
	return cells


## Dopełnienie w granicach `bounds` (np. morze = wszystko poza lądem).
static func inverted(cells: Dictionary, bounds: Rect2i) -> Dictionary:
	var result := {}
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			if not cells.has(Vector2i(x, y)):
				result[Vector2i(x, y)] = true
	return result


## Usuwa z `cells` wierzchołki bliżej niż `distance` od `other`: kratka może łączyć tylko dwa tereny,
## więc między różnymi terenami musi zostać pas trawy.
static func keep_away(cells: Dictionary, other: Dictionary, distance := 2) -> void:
	for v: Vector2i in cells.keys():
		if _near(v, other, distance - 1):
			cells.erase(v)


## Wierzchołki wysokiego terenu razem ze ścianą wysoką na `rows` rzędów poniżej.
static func with_wall(high: Dictionary, rows := 1) -> Dictionary:
	var result := high.duplicate()
	for v: Vector2i in high:
		for row in range(1, rows + 1):
			result[v + Vector2i.DOWN * row] = true
	return result


## Wyższe piętro góry przycięte do niższego (`below`): razem ze ścianą (`rows` rzędów) i kratką zapasu mieści się
## na jego wierzchu, więc żadna kratka nie łączy dwóch ścian.
static func stacked(cells: Dictionary, below: Dictionary, rows: int) -> Dictionary:
	var result := {}
	for v: Vector2i in cells:
		if _fits(Rect2i(v - Vector2i.ONE, Vector2i(3, rows + 3)), below):
			result[v] = true
	return result


## Prostuje dolny brzeg kształtu w kolumnach `from_x`..`to_x` (do najwyżej położonego z nich), np. ścianę pod wodospadem.
static func level_bottom(cells: Dictionary, from_x: int, to_x: int) -> void:
	var lowest := {}  # kolumna -> najniższy wierzchołek
	for v: Vector2i in cells:
		if v.x >= from_x and v.x <= to_x:
			lowest[v.x] = maxi(lowest.get(v.x, v.y), v.y)
	if lowest.is_empty():
		return
	var bottom: int = lowest.values().min()
	for v: Vector2i in cells.keys():
		if v.x >= from_x and v.x <= to_x and v.y > bottom:
			cells.erase(v)


static func _fits(area: Rect2i, cells: Dictionary) -> bool:
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			if not cells.has(Vector2i(x, y)):
				return false
	return true


## Poprawia kształt, żeby każda kratka miała kafelek: usuwa pojedyncze wypustki, a wąskie przerwy zasypuje.
## Dodaje tylko wierzchołki, których sam zaraz by nie usunął, a liczba przebiegów jest ograniczona.
static func smooth(cells: Dictionary, bounds: Rect2i) -> void:
	for pass_index in MAX_PASSES:
		var changed := false
		for y in range(bounds.position.y, bounds.end.y):
			for x in range(bounds.position.x, bounds.end.x):
				var v := Vector2i(x, y)
				var above := cells.has(v + Vector2i.UP)
				var below := cells.has(v + Vector2i.DOWN)
				var left := cells.has(v + Vector2i.LEFT)
				var right := cells.has(v + Vector2i.RIGHT)
				if cells.has(v):
					if not (above or below) or not (left or right):
						cells.erase(v)
						changed = true
				elif (above or below) and (left or right) \
						and ((above and (below or cells.has(v + Vector2i.DOWN * 2))) or (left and right)):
					cells[v] = true
					changed = true
		if not changed:
			return


## Usuwa skrawki: spójne kawałki mniejsze niż `min_size` wierzchołków (dziurki w brzegu, okruchy wysp).
static func drop_specks(cells: Dictionary, min_size: int) -> void:
	var seen := {}
	for start: Vector2i in cells.keys():
		if seen.has(start) or not cells.has(start):
			continue
		var piece := MapReach.reachable(start, WHOLE_WORLD, func(v: Vector2i) -> bool: return cells.has(v))
		seen.merge(piece)
		if piece.size() < min_size:
			for v: Vector2i in piece:
				cells.erase(v)


static func _near(v: Vector2i, cells: Dictionary, reach: int) -> bool:
	for dy in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			if cells.has(v + Vector2i(dx, dy)):
				return true
	return false
