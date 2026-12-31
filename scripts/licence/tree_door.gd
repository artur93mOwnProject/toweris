class_name TreeDoor
extends Interactable
## Drzwi Hanataki: światło drzewa sączy się szparami i oddycha. Bez Liścia ledwo się tlą, posiadaczom Liścia świecą
## jaśniej, a na dotknięcie odpowiadają błyskiem. Działają też w pauzie świata, bo grają w scenkach.

const BREATH := 3.2  ## sekundy jednego oddechu światła
const BREATH_DEPTH := 0.16
const FLARE := 0.6
const FLARE_TIME := 1.4
const DIM := 0.42  ## jasność szpar bez Liścia

@export var awake_flag := "licence_earned"

var _power := 0.0  ## 0 = ledwo się tli, 1 = drzwi poznały Liść
var _flare := 0.0
var _time := 0.0

@onready var _seams: Sprite2D = $Seams
@onready var _leaf: Sprite2D = $Leaf
@onready var _pool: Sprite2D = $Pool


func _ready() -> void:
	super()
	process_mode = Node.PROCESS_MODE_ALWAYS
	_power = 1.0 if Game.has_flag(awake_flag) else 0.0
	_show()


func _process(delta: float) -> void:
	_time += delta
	_show()


func attend(_from: Vector2i) -> void:
	flare()


## Drzwi poznają Liść: znak na skrzydłach zapala się na stałe.
func awaken(time: float) -> void:
	flare()
	var tween := create_tween()
	tween.tween_property(self, "_power", 1.0, time).set_trans(Tween.TRANS_SINE)
	await tween.finished


## Krótki błysk, który gaśnie.
func flare() -> void:
	create_tween().tween_property(self, "_flare", 0.0, FLARE_TIME).from(FLARE)


func _show() -> void:
	var breath := sin(_time * TAU / BREATH) * BREATH_DEPTH
	_seams.modulate.a = clampf(lerpf(DIM, 0.95, _power) + breath + _flare, 0.0, 1.0)
	_leaf.modulate.a = clampf(_power * (0.85 + breath) + _flare * 0.7, 0.0, 1.0)
	_pool.modulate.a = clampf(lerpf(0.22, 0.75, _power) + breath * 0.6 + _flare * 0.5, 0.0, 1.0)
