class_name QuestMarkerArt
extends RefCounted
## Piksele znacznika zadania („!” i „?”) i miejsce nad postacią, w którym ma wisieć.
## Sam kształt i obliczenia; rysuje QuestMarkerView.

const GAP := 2  ## odstęp w pikselach między czubkiem postaci a obrysem znacznika
const OUTLINE := 1
const DEFAULT_TOP := -24.0  ## czubek, gdy obiekt nie ma sprite'a

const SHAPES := {
	TalkRule.Marker.QUEST: [
		"###",
		"###",
		"###",
		"###",
		"###",
		".#.",
		"...",
		"###",
		"###",
	],
	TalkRule.Marker.TURN_IN: [
		".###.",
		"##.##",
		"...##",
		"..##.",
		"..#..",
		"..#..",
		".....",
		"..#..",
		"..#..",
	],
}


## Piksele znaku: lewy górny róg w (0, 0). Pusta lista dla NONE.
static func pixels(marker: TalkRule.Marker) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var rows: Array = SHAPES.get(marker, [])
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


## Gdzie postawić lewy górny róg znaku, żeby był wyśrodkowany i wisiał nad `top` (y czubka postaci).
static func origin(marker: TalkRule.Marker, top: float) -> Vector2:
	var rows: Array = SHAPES.get(marker, [""])
	var width := (rows[0] as String).length()
	return Vector2(-ceili(width / 2.0), floori(top) - GAP - OUTLINE - rows.size())


## Y najwyższego widocznego piksela sprite'a (bez przezroczystego marginesu płótna), względem rodzica.
static func top_of(sprite: Sprite2D) -> float:
	if sprite == null or sprite.texture == null:
		return DEFAULT_TOP
	var top := sprite.position.y + sprite.offset.y
	if sprite.centered:
		top -= sprite.texture.get_height() / 2.0
	return top + sprite.texture.get_image().get_used_rect().position.y
