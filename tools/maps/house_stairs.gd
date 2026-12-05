class_name HouseStairs
extends RefCounted
## Schody domu bohatera: jeden prosty bieg wzdłuż tylnej ściany (/wnetrza, „Jak robimy schody”).
## Parter i piętro to te same schody, więc ich kratki, trasy i wysokości są tu w jednym miejscu.
## Na parterze bieg wznosi się w prawo od dolnego stopnia (9,3) do górnego (13,3); na piętrze nad nim jest otwór
## w podłodze, górny stopień (13,3) i podest przy prawej ścianie (kolumna 14).

## Parter: dolny stopień (wejście) i reszta biegu (zablokowana, bohater idzie po niej tylko trasą).
const GROUND_ENTRY := Rect2i(9, 3, 1, 1)
const GROUND_FLIGHT := Rect2i(10, 3, 4, 1)
const GROUND_FOOT := Vector2i(8, 3)  ## tu bohater staje po zejściu z piętra (w osi biegu)
const RISE := 11  ## o ile pikseli wyżej jest każda kolejna kratka biegu (jak stopnie na obrazie parteru)

## Piętro: górny stopień (wejście) i otwór schodów (zablokowany poza górnym stopniem).
const UPPER_ENTRY := Rect2i(13, 3, 1, 1)
const UPPER_WELL := Rect2i(9, 3, 5, 2)
const UPPER_LANDING := Vector2i(14, 4)  ## tu bohater staje po wejściu z parteru (podest za górnym stopniem)
const SINK := 6  ## o ile pikseli niżej jest każda kolejna kratka w głąb otworu

const UP: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT]
const DOWN: Array[Vector2i] = [Vector2i.LEFT, Vector2i.LEFT, Vector2i.LEFT, Vector2i.LEFT]
## Przybycie na piętro: z głębi otworu w górę biegu, przez górny stopień na podest.
const ARRIVE_UPPER: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN]
## Przybycie na parter: z górnego końca biegu w dół, z dolnego stopnia na podłogę.
const ARRIVE_GROUND: Array[Vector2i] = [Vector2i.LEFT, Vector2i.LEFT, Vector2i.LEFT, Vector2i.LEFT, Vector2i.LEFT]


## Wysokości bohatera na trasie po biegu na parterze.
static func ground_lifts(start: Vector2i, dirs: Array[Vector2i]) -> Array[int]:
	return StairWalk.lifts(start, dirs, GROUND_ENTRY.position, Vector2i.RIGHT, RISE)


## Wysokości bohatera na trasie w otworze na piętrze (ujemne: w głąb).
static func upper_lifts(start: Vector2i, dirs: Array[Vector2i]) -> Array[int]:
	return StairWalk.lifts(start, dirs, UPPER_ENTRY.position, Vector2i.LEFT, -SINK)
