class_name QuestMarkerArt
extends RefCounted
## Piksele znaczników nad postacią lub przedmiotem („!”, „?”, błysk) i miejsce, w którym mają wisieć.
## Sam kształt i obliczenia; rysuje QuestMarkerView.

const GAP := 2  ## odstęp w pikselach między czubkiem obiektu a obrysem znacznika
const OUTLINE := 1
const FRAME_TIME := 0.4  ## sekundy na klatkę mrugania

## Klatki każdego znacznika (wszystkie klatki jednego znacznika mają ten sam rozmiar).
const SHAPES := {
	TalkRule.Marker.QUEST: [[
		"###",
		"###",
		"###",
		"###",
		"###",
		".#.",
		"...",
		"###",
		"###",
	]],
	TalkRule.Marker.TURN_IN: [[
		".###.",
		"##.##",
		"...##",
		"..##.",
		"..#..",
		"..#..",
		".....",
		"..#..",
		"..#..",
	]],
	TalkRule.Marker.PICKUP: [[
		"...#...",
		"...#...",
		"..###..",
		"#######",
		"..###..",
		"...#...",
		"...#...",
	], [
		".......",
		".......",
		"...#...",
		"..###..",
		"...#...",
		".......",
		".......",
	]],
}


## Która klatka w chwili `time` (sekundy).
static func frame_at(marker: TalkRule.Marker, time: float) -> int:
	var count: int = SHAPES.get(marker, [[]]).size()
	return int(time / FRAME_TIME) % count


## Piksele znaku: lewy górny róg w (0, 0). Pusta lista dla NONE.
static func pixels(marker: TalkRule.Marker, frame := 0) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if not SHAPES.has(marker):
		return result
	var rows: Array = SHAPES[marker][frame]
	for y in rows.size():
		for x in (rows[y] as String).length():
			if rows[y][x] == "#":
				result.append(Vector2i(x, y))
	return result


## Obrys: puste piksele stykające się ze znakiem (także rogami).
static func outline(shape: Array[Vector2i]) -> Array[Vector2i]:
	var found := {}
	for pixel in shape:
		for dx in range(-OUTLINE, OUTLINE + 1):
			for dy in range(-OUTLINE, OUTLINE + 1):
				var near := pixel + Vector2i(dx, dy)
				if not shape.has(near):
					found[near] = true
	var result: Array[Vector2i] = []
	result.assign(found.keys())
	return result


## Gdzie postawić lewy górny róg znaku, żeby wisiał nad środkiem obiektu o granicach `bounds`.
static func origin(marker: TalkRule.Marker, bounds: Rect2) -> Vector2:
	var rows: Array = SHAPES.get(marker, [[""]])[0]
	var width := (rows[0] as String).length()
	return Vector2(floori(bounds.get_center().x) - ceili(width / 2.0),
			floori(bounds.position.y) - GAP - OUTLINE - rows.size())
