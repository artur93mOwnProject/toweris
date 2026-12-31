class_name WorldMarks
extends RefCounted
## Kolorowe znaczki miejsc na minimapie (piksele): osady, ruiny, kwitnące drzewo, inne wejścia.

const COLORS: Dictionary[String, Color] = {
	"r": Color("d8402f"), "R": Color("ff7a52"), "w": Color("fff1cf"), "d": Color("5a3020"), "p": Color("ff9ec4"), "P": Color("ffd0e2"),
	"b": Color("7a4a2a"), "s": Color("cfc7b4"), "S": Color("f3eee0"), "y": Color("ffe066"),
}
const TOWN: Array[String] = ["..R..", ".RRr.", "RRrrr", ".wdw.", ".wdw."]
const RUINS: Array[String] = ["SSss", "S..s", "S..s"]
const TREE: Array[String] = [".Pp.", "PPpp", ".bb."]
const PLACE: Array[String] = [".y.", "yyy", ".y."]
## Nazwa mapy -> znaczek; reszta wejść dostaje PLACE.
const BY_MAP: Dictionary[String, Array] = {"village": TOWN, "kohaku": TOWN, "wakaba": TOWN, "ruins": RUINS, "blossom": TREE}


static func for_map(map_path: String) -> Array[String]:
	var rows: Array[String] = []
	rows.assign(BY_MAP.get(map_path.get_file().get_basename(), PLACE))
	return rows


## Znaczek środkiem w `center`, z ciemnym obrysem.
static func draw(item: CanvasItem, rows: Array[String], center: Vector2) -> void:
	var corner := (center - Vector2(rows[0].length(), rows.size()) / 2.0).round()
	for outline: bool in [true, false]:
		for y in rows.size():
			for x in rows[y].length():
				if rows[y][x] == ".":
					continue
				var spot := Rect2(corner + Vector2(x, y), Vector2.ONE)
				if outline:
					item.draw_rect(spot.grow(1.0), UiStyle.COLOR_OUTLINE)
				else:
					item.draw_rect(spot, COLORS[rows[y][x]])
