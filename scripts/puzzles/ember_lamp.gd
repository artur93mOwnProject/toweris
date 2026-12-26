class_name EmberLamp
extends Interactable
## Stara latarnia górników: bohater zapala ją swoją iskrą albo zabiera iskrę z powrotem (RootLight).
## Stan to flaga fabularna, więc zapisuje się razem z grą. Gdy brakuje iskier, zostaje zwykła rozmowa (`talk`).
## Latarnia sygnałowa (`beam`) zamiast świecić dookoła wysyła promień. Zalana (FloodZone) gaśnie i oddaje iskrę.

const FLAME_FPS := 7.0
const FRAMES := 4

@export var lit_flag := ""
@export var beam := Vector2i.ZERO  ## kierunek promienia; ZERO = zwykłe światło dookoła
@export var flooded_talk: Dialogue  ## co mówi bohater, gdy latarnia stoi w wodzie

var _clock := 0.0

@onready var _fire: Node2D = $Fire  # osobny węzeł: złoty obrys obejmuje samą latarnię
@onready var _flame: Sprite2D = $Fire/Flame


func _ready() -> void:
	super()
	add_to_group(PuzzleMap.LAMPS)
	if beam == Vector2i.LEFT:  # soczewka jest narysowana po prawej
		($Sprite as Sprite2D).flip_h = true
		_fire.scale.x = -1.0
	_refresh()


func _process(delta: float) -> void:
	_clock += delta
	_flame.frame = int(_clock * FLAME_FPS) % FRAMES


func is_lit() -> bool:
	return Game.has_flag(lit_flag)


func use() -> bool:
	if PuzzleMap.is_flooded(get_tree(), cell):
		DialogueService.play(flooded_talk)
		return true
	if not RootLight.can_toggle(is_lit(), PuzzleMap.lit_count(get_tree())):
		return false
	if is_lit():
		Game.clear_flag(lit_flag)
		Sound.play(&"vanish")
	else:
		Game.set_flag(lit_flag)
		Sound.play(&"fire")
	return true


func _on_flag_set(flag: String) -> void:
	super(flag)
	if is_lit() and PuzzleMap.is_flooded(get_tree(), cell):
		Game.clear_flag(lit_flag)  # iskra wraca do bohatera
		Sound.play(&"vanish")
		return
	_refresh()


func _refresh() -> void:
	_fire.visible = is_lit()
