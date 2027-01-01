class_name OrderLamp
extends Interactable
## Przydrożna latarnia z zagadki o kolejności (LampOrder): bohater zapala ją klawiszem akcji.

const FLAME_FPS := 7.0
const FRAMES := 4
const SPUTTER_TIME := 0.5  ## tyle płomień trzyma się na latarni zapalonej nie po kolei

@export var prefix := ""
@export var step := 0  ## która z kolei ma się zapalić (od 0)
@export var count := 1  ## ile jest latarni

var _clock := 0.0
var _sputter := 0.0

@onready var _fire: Node2D = $Fire
@onready var _flame: Sprite2D = $Fire/Flame


func _ready() -> void:
	super()
	_refresh()


func _process(delta: float) -> void:
	_clock += delta
	_flame.frame = int(_clock * FLAME_FPS) % FRAMES
	if _sputter > 0.0:
		_sputter -= delta
		if _sputter <= 0.0:
			_refresh()


func is_lit() -> bool:
	return Game.has_flag(_order().flag(step))


func has_action(_context: TalkContext) -> bool:
	return not is_lit()


func use() -> bool:
	match _order().light(step, Game.has_flag, Game.set_flag, Game.clear_flag):
		LampOrder.Result.LIT, LampOrder.Result.SOLVED:
			Sound.play(&"fire")
		LampOrder.Result.WRONG:
			Sound.play(&"vanish")
			_sputter = SPUTTER_TIME
			_fire.visible = true
		_:
			return false
	return true


func _on_flag_set(flag: String) -> void:
	super(flag)
	_refresh()


func _order() -> LampOrder:
	return LampOrder.new(prefix, count)


func _refresh() -> void:
	_fire.visible = is_lit() or _sputter > 0.0
