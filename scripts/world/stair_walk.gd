class_name StairWalk
extends RefCounted
## Przejście po schodach jako kilka kroków: bohater wchodzi na stopnie i znika w głębi (wejście)
## albo pojawia się na stopniach i z nich schodzi (przybycie na drugie piętro).
## Trasa to lista kierunków pojedynczych kroków (np. [RIGHT, DOWN, DOWN]), liczona od kratki startu.

## Kolor bohatera w głębi schodów: ciemny i przezroczysty (otwór w podłodze, koniec biegu).
const HIDDEN := Color(0.3, 0.3, 0.3, 0.0)


## Kratki kolejnych kroków od `start` (bez samego startu).
static func cells(start: Vector2i, dirs: Array[Vector2i]) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var c := start
	for dir in dirs:
		c += dir
		result.append(c)
	return result


## Kratka, z której trzeba ruszyć, żeby trasą `dirs` dojść do `end`.
static func start_for(end: Vector2i, dirs: Array[Vector2i]) -> Vector2i:
	var c := end
	for dir in dirs:
		c -= dir
	return c


## Czy trasa to same pojedyncze kroki w czterech kierunkach.
static func is_valid(dirs: Array[Vector2i]) -> bool:
	return dirs.all(func(d: Vector2i) -> bool: return absi(d.x) + absi(d.y) == 1)


## Kolor bohatera po kroku `step` z `count` (0 = start): przy wejściu znika, przy przybyciu się wyłania.
static func tint(step: int, count: int, entering: bool) -> Color:
	var t := clampf(float(step) / maxf(count, 1), 0.0, 1.0)
	return Color.WHITE.lerp(HIDDEN, t) if entering else HIDDEN.lerp(Color.WHITE, t)


## Wysokość bohatera nad podłogą (piksele w górę ekranu) na kratce `cell` biegu schodów: bieg zaczyna się
## na `anchor` (wysokość 0) i biegnie w stronę `up`, każda kratka dalej to `rise` pikseli wyżej
## (ujemne = niżej, np. stopnie w dół otworu). Kratki poza biegiem mają wysokość 0.
static func lift(cell: Vector2i, anchor: Vector2i, up: Vector2i, rise: int) -> int:
	var offset := cell - anchor
	var k := offset.x * up.x + offset.y * up.y
	return k * rise if k > 0 and offset == up * k else 0


## Wysokości bohatera na trasie: na starcie i po każdym kroku (rozmiar dirs.size() + 1).
static func lifts(start: Vector2i, dirs: Array[Vector2i], anchor: Vector2i, up: Vector2i, rise: int) -> Array[int]:
	var result: Array[int] = [lift(start, anchor, up, rise)]
	for c in cells(start, dirs):
		result.append(lift(c, anchor, up, rise))
	return result
