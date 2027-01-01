class_name SapVein
extends Node2D
## Żyłka soku w podłodze od płyty albo szczeliny do tego, co ona porusza: ciemna, a gdy działa, płynie nią światło.
## Dzięki niej widać, co otwiera co, bez żadnego napisu.

const GROOVE := Color("1c1a24")
const DULL := Color("4d5a3c")
const BRIGHT := Color("e8c24a")
const SPARK := Color("fff3b4")
const STEPS_PER_SECOND := 24.0
const PULSE_GAP := 22  ## co tyle pikseli biegnie jasna kropla
const PULSE_LENGTH := 5

@export var points := PackedVector2Array()  ## łamana w pikselach mapy, od źródła do celu
@export var circuit := ""  ## świeci, gdy ktoś stoi na płycie tego obwodu
@export var lit_flag := ""  ## albo gdy ta flaga jest ustawiona

var _dots := PackedVector2Array()
var _lit := false
var _step := 0


func _ready() -> void:
	for i in range(1, points.size()):
		var way := (points[i] - points[i - 1]).sign()
		var at := points[i - 1]
		while at != points[i]:
			_dots.append(at)
			at += way


func _process(_delta: float) -> void:
	var lit := _is_lit()
	var step := int(Time.get_ticks_msec() / 1000.0 * STEPS_PER_SECOND)
	if lit != _lit or (lit and step != _step):
		_lit = lit
		_step = step
		queue_redraw()


func _draw() -> void:
	for dot in _dots:
		draw_rect(Rect2(dot - Vector2.ONE, Vector2.ONE * 3), GROOVE)
	for i in _dots.size():
		var color := DULL
		if _lit:
			color = SPARK if posmod(i - _step, PULSE_GAP) < PULSE_LENGTH else BRIGHT
		draw_rect(Rect2(_dots[i], Vector2.ONE), color)


func _is_lit() -> bool:
	if not lit_flag.is_empty() and Game.has_flag(lit_flag):
		return true
	return get_tree().get_nodes_in_group(RootPlate.GROUP).any(func(plate: RootPlate) -> bool:
		return plate.is_pressed() and not circuit.is_empty() and plate.circuit == circuit)
