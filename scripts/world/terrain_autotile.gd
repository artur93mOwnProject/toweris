class_name TerrainAutotile
extends RefCounted
## Dobiera kafelek ścieżki (ziemia na trawie, TilesetFloor z Ninja Adventure) do sąsiadów:
## krawędzie i narożniki zewnętrzne, gdy obok jest trawa, oraz narożniki wewnętrzne, gdy trawa jest
## tylko po skosie. Zestaw ma tylko 13 kafelków, więc nie każdy kształt da się narysować
## (np. ścieżka 1-kratkowa); smooth() poszerza ścieżkę tam, gdzie trzeba, żeby wszystko pasowało.

const CENTER := Vector2i(1, 8)

## Krawędzie wg brakujących sąsiadów: [góra, dół, lewo, prawo] → kafelek z bloku 3×3 (0..2, 7..9).
const EDGES := {
	[true, false, true, false]: Vector2i(0, 7),
	[true, false, false, false]: Vector2i(1, 7),
	[true, false, false, true]: Vector2i(2, 7),
	[false, false, true, false]: Vector2i(0, 8),
	[false, false, false, true]: Vector2i(2, 8),
	[false, true, true, false]: Vector2i(0, 9),
	[false, true, false, false]: Vector2i(1, 9),
	[false, true, false, true]: Vector2i(2, 9),
}

## Skosy, które muszą być ścieżką, żeby kafelek krawędzi lub narożnika wyglądał poprawnie.
const REQUIRED_DIAGONALS := {
	[true, false, false, false]: [Vector2i(-1, 1), Vector2i(1, 1)],
	[false, true, false, false]: [Vector2i(-1, -1), Vector2i(1, -1)],
	[false, false, true, false]: [Vector2i(1, -1), Vector2i(1, 1)],
	[false, false, false, true]: [Vector2i(-1, -1), Vector2i(-1, 1)],
	[true, false, true, false]: [Vector2i(1, 1)],
	[true, false, false, true]: [Vector2i(-1, 1)],
	[false, true, true, false]: [Vector2i(1, -1)],
	[false, true, false, true]: [Vector2i(-1, -1)],
}
const MAX_SMOOTH_PASSES := 20

## Narożniki wewnętrzne: trawa tylko po skosie (kierunek skosu → kafelek z trawą w tym rogu).
const INNER_CORNERS := {
	Vector2i(1, 1): Vector2i(5, 8),
	Vector2i(-1, 1): Vector2i(6, 8),
	Vector2i(1, -1): Vector2i(5, 9),
	Vector2i(-1, -1): Vector2i(6, 9),
}


## Poszerza ścieżkę (dodaje komórki do `cells`), aż każdą komórkę da się narysować kafelkami zestawu.
## `bounds` ogranicza dodawane komórki do mapy (komórki spoza niej są pomijane).
static func smooth(cells: Dictionary, bounds: Rect2i) -> void:
	for pass_index in MAX_SMOOTH_PASSES:
		var added := false
		for cell: Vector2i in cells.keys():
			for fix in fixes_for(cell, cells):
				if bounds.has_point(fix) and not cells.has(fix):
					cells[fix] = true
					added = true
		if not added:
			return


## Komórki, których brakuje, żeby `cell` miała poprawny kafelek (pusta tablica = wszystko pasuje).
static func fixes_for(cell: Vector2i, cells: Dictionary) -> Array[Vector2i]:
	var missing := _missing_sides(cell, cells)
	var fixes: Array[Vector2i] = []
	if not missing.has(true):
		var gaps: Array[Vector2i] = []
		for diagonal: Vector2i in INNER_CORNERS:
			if not cells.has(cell + diagonal):
				gaps.append(cell + diagonal)
		if gaps.size() > 1:
			fixes.append_array(gaps)  # kilka narożników naraz: zestaw nie ma takiego kafelka
	elif REQUIRED_DIAGONALS.has(missing):
		for diagonal: Vector2i in REQUIRED_DIAGONALS[missing]:
			if not cells.has(cell + diagonal):
				fixes.append(cell + diagonal)
	else:
		# Ścieżka 1-kratkowa albo koniec ślepej odnogi: poszerz w dół / w prawo.
		fixes.append(cell + (Vector2i.DOWN if missing[0] and missing[1] else Vector2i.RIGHT))
		if missing[0] and missing[1] and missing[2] and missing[3]:
			fixes.append(cell + Vector2i.RIGHT)
	return fixes


## Kafelek dla komórki ścieżki `cell`; `cells` to zbiór wszystkich komórek ścieżki (klucze słownika).
static func tile_for(cell: Vector2i, cells: Dictionary) -> Vector2i:
	var missing := _missing_sides(cell, cells)
	if EDGES.has(missing):
		return EDGES[missing]
	if missing.has(true):
		return CENTER  # ścieżka 1-kratkowa: brak kafelka w zestawie
	for diagonal: Vector2i in INNER_CORNERS:
		if not cells.has(cell + diagonal):
			return INNER_CORNERS[diagonal]
	return CENTER


## Których sąsiadów brakuje: [góra, dół, lewo, prawo].
static func _missing_sides(cell: Vector2i, cells: Dictionary) -> Array:
	return [
		not cells.has(cell + Vector2i.UP),
		not cells.has(cell + Vector2i.DOWN),
		not cells.has(cell + Vector2i.LEFT),
		not cells.has(cell + Vector2i.RIGHT),
	]
