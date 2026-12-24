class_name ElementMark
extends Control
## Mała ikona żywiołu przy umiejętności (lista w walce, karta, lista i kwiat w menu): na razie płomień ognia.
## Rysowana w kodzie po pikselach (SHAPES: o = obrys, c = kolor żywiołu, l = jasny środek).

const SIZE := Vector2(9, 11)
const LIGHT := Color("ffe9a0")
const SHAPES := {  ## żywioł bez wpisu nie ma jeszcze ikony
	Element.Kind.FIRE: [
		"....o....",
		"...oco...",
		"...occo..",
		"..occco..",
		".occcco.o",
		"occccccoo",
		"occclccco",
		"occlllcco",
		"occlllcco",
		".occlcco.",
		"..ooooo..",
	],
}

var element := Element.Kind.NONE:
	set(value):
		element = value
		visible = SHAPES.has(value)
		queue_redraw()


func _init() -> void:
	custom_minimum_size = SIZE
	size = SIZE
	visible = false


func _draw() -> void:
	paint(self, Vector2.ZERO, element)


## Rysuje ikonę na `item` lewym górnym rogiem w `at`; żywioł bez ikony nic nie rysuje.
static func paint(item: CanvasItem, at: Vector2, kind: Element.Kind) -> void:
	var colors := {"o": UiStyle.COLOR_OUTLINE, "c": Element.COLORS.get(kind, Color.WHITE), "l": LIGHT}
	var rows: Array = SHAPES.get(kind, [])
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if colors.has(row[x]):
				item.draw_rect(Rect2(at + Vector2(x, y), Vector2.ONE), colors[row[x]])
