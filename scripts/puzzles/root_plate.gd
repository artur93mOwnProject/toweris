class_name RootPlate
extends Interactable
## Płyta korzeniowa: zapada się, gdy ktoś na niej stoi, i trzyma otwarte zapory swojego obwodu (PlateGate).
## Można po niej chodzić. Enter przed płytą wysyła na nią towarzysza albo woła go z powrotem.

signal changed  ## ktoś stanął albo zszedł

const GROUP := "root_plates"

@export var circuit := ""
@export var wait_flag := ""  ## ustawiona, gdy towarzysz ma tu czekać (zapis gry)
@export var pressed_texture: Texture2D

var _pressed := false

@onready var _sprite: Sprite2D = $Sprite
@onready var _free_texture := _sprite.texture
@onready var _glow: CanvasItem = $Glow


func _ready() -> void:
	super()
	add_to_group(GROUP)
	_glow.hide()


func _process(_delta: float) -> void:
	var pressed := standing(get_tree()).has(cell)
	if pressed == _pressed:
		return
	_pressed = pressed
	_sprite.texture = pressed_texture if pressed else _free_texture
	_glow.visible = pressed
	Sound.play(&"block")
	changed.emit()


func blocks(_c: Vector2i) -> bool:
	return false


func addressed_at(c: Vector2i) -> bool:
	return c == cell


func has_action(_context: TalkContext) -> bool:
	return Partner.for_map(get_parent()) != null


func use() -> bool:
	var partner := Partner.for_map(get_parent())
	if partner:
		partner.order_at(self)
	return partner != null


func is_pressed() -> bool:
	return _pressed


## Kratki, na których ktoś stoi; `without`: nie licząc tej osoby.
static func standing(tree: SceneTree, without: Node = null) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for who in tree.get_nodes_in_group("hero") + tree.get_nodes_in_group(Partner.GROUP):
		if who != without:
			cells.append(who.get("cell"))
	return cells
