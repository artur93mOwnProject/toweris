class_name SparkOrbit
extends Node2D
## Iskry krążące wokół bohatera: tyle, ile ma ich przy sobie (RootLight). Zapalenie latarni zabiera jedną.

const RADIUS := Vector2(15, 5)
const HEIGHT := -14.0
const SPEED := 2.2  ## radiany na sekundę
## Płomyk rysowany pikselami: o = brzeg, y = środek, w = najjaśniejszy.
const SHAPE: Array[String] = ["..o..", ".oo..", ".oyo.", "oyyo.", "oywyo", "oywyo", ".oyo."]
const COLORS := {"o": Color("e8701c"), "y": Color("ffbe40"), "w": Color("fff0b0")}

var _clock := 0.0
var _hero: Node2D


func _ready() -> void:
	z_index = 51  # nad kręgiem światła bohatera
	var bright := CanvasItemMaterial.new()
	bright.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED  # półmrok sztolni nie gasi iskier
	material = bright


func _process(delta: float) -> void:
	_clock += delta
	_hero = get_tree().get_first_node_in_group("hero") as Node2D
	visible = _hero != null and _hero.is_visible_in_tree()
	if visible:
		position = _hero.position.round()
		queue_redraw()


func _draw() -> void:
	for i in RootLight.sparks_left(PuzzleMap.lit_count(get_tree())):
		draw_spark(self, orbit_spot(_clock, i))


## Gdzie jest iskra nr `index` względem stóp tego, wokół kogo krąży (też w walce: SparkView).
static func orbit_spot(clock: float, index: int) -> Vector2:
	var angle := clock * SPEED + TAU * index / RootLight.SPARKS
	return (Vector2(cos(angle), sin(angle)) * RADIUS + Vector2(0, HEIGHT)).round()


static func draw_spark(canvas: CanvasItem, center: Vector2) -> void:
	var corner := center - Vector2(2, 3)
	for y in SHAPE.size():
		for x in SHAPE[y].length():
			if COLORS.has(SHAPE[y][x]):
				canvas.draw_rect(Rect2(corner + Vector2(x, y), Vector2.ONE), COLORS[SHAPE[y][x]])
