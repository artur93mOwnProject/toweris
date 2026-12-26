class_name EmberLamp
extends Interactable
## Stara latarnia górników: bohater zapala ją swoją iskrą albo zabiera iskrę z powrotem (RootLight).
## Stan to flaga fabularna, więc zapisuje się razem z grą. Gdy brakuje iskier, zostaje zwykła rozmowa (`talk`).

const GROUP := "ember_lamps"
const FLAME_FPS := 7.0
const FRAMES := 4

@export var lit_flag := ""

var _clock := 0.0

@onready var _fire: Node2D = $Fire  # osobny węzeł: złoty obrys obejmuje samą latarnię
@onready var _flame: Sprite2D = $Fire/Flame


func _ready() -> void:
	super()
	add_to_group(GROUP)
	_refresh()


func _process(delta: float) -> void:
	_clock += delta
	_flame.frame = int(_clock * FLAME_FPS) % FRAMES


func is_lit() -> bool:
	return Game.has_flag(lit_flag)


## Kratki latarni, które się teraz palą na mapie.
static func lit_cells(tree: SceneTree) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for lamp: EmberLamp in tree.get_nodes_in_group(GROUP):
		if lamp.is_lit():
			cells.append(Grid.to_cell(lamp.position))
	return cells


func use() -> bool:
	if not RootLight.can_toggle(is_lit(), lit_cells(get_tree()).size()):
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
	_refresh()


func _refresh() -> void:
	_fire.visible = is_lit()
