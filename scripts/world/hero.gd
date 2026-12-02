class_name Hero
extends Node2D
## Bohater na mapie: chodzi po kratkach (1 krok = 1 kafelek 16 px).
## Nie wejdzie na kafelek z warstwy Obstacles ani poza warstwę Ground.

signal stepped(cell: Vector2i)
signal encountered(monster: Monster)  # bohater wszedł na potwora

const TILE_SIZE := 16
const ACTIONS := {
	"move_up": Vector2i.UP,
	"move_down": Vector2i.DOWN,
	"move_left": Vector2i.LEFT,
	"move_right": Vector2i.RIGHT,
}
const TEXTURES := {
	Vector2i.UP: preload("res://assets/sprites/hero/north.png"),
	Vector2i.DOWN: preload("res://assets/sprites/hero/south.png"),
	Vector2i.LEFT: preload("res://assets/sprites/hero/west.png"),
	Vector2i.RIGHT: preload("res://assets/sprites/hero/east.png"),
}
const SPRITE_OFFSET_Y := -8.0  # stopy bohatera na dole kratki
const BOB_HEIGHT := 2.0  # podskok w trakcie kroku (brak animacji chodu)

@export var step_time := 0.16
@export var ground: TileMapLayer
@export var obstacles: TileMapLayer

var cell := Vector2i.ZERO
var facing := Vector2i.DOWN

var _moving := false
var _held: Array[Vector2i] = []  # wciśnięte kierunki, ostatnio wciśnięty na początku

@onready var _sprite: Sprite2D = $Sprite
@onready var _camera: Camera2D = $Camera


func _ready() -> void:
	add_to_group("hero")
	cell =Vector2i((position / TILE_SIZE).floor())
	position = _cell_to_position(cell)
	_set_facing(facing)
	_fit_camera_to_map()


func _unhandled_input(event: InputEvent) -> void:
	for action: String in ACTIONS:
		var dir: Vector2i = ACTIONS[action]
		if event.is_action_pressed(action):
			_held.erase(dir)
			_held.push_front(dir)
		elif event.is_action_released(action):
			_held.erase(dir)


func _process(_delta: float) -> void:
	if not _moving:
		_try_step()


## Przenosi bohatera od razu na kratkę (wejście na mapę, teleport, testy).
func place_at(c: Vector2i) -> void:
	cell = c
	position = _cell_to_position(c)


func can_enter(target: Vector2i) -> bool:
	if ground == null or ground.get_cell_source_id(target) == -1:
		return false
	if obstacles and obstacles.get_cell_source_id(target) != -1:
		return false
	for blocker in get_tree().get_nodes_in_group("blockers"):
		if blocker.blocks(target):
			return false
	return true


func _try_step() -> void:
	var dir := _current_direction()
	if dir == Vector2i.ZERO:
		return
	_set_facing(dir)
	var monster := _monster_at(cell + dir)
	if monster:
		_held.clear()  # po walce bohater nie rusza sam dalej
		encountered.emit(monster)
	elif can_enter(cell + dir):
		_step(dir)


func _monster_at(target: Vector2i) -> Monster:
	for m: Monster in get_tree().get_nodes_in_group("monsters"):
		if m.occupies(target):
			return m
	return null


func _current_direction() -> Vector2i:
	# Odfiltruj klawisze puszczone, gdy okno nie miało fokusu.
	_held = _held.filter(func(d: Vector2i) -> bool: return Input.is_action_pressed(ACTIONS.find_key(d)))
	return _held[0] if not _held.is_empty() else Vector2i.ZERO


func _step(dir: Vector2i) -> void:
	_moving = true
	cell += dir
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position", _cell_to_position(cell), step_time)
	var bob := create_tween()
	bob.tween_property(_sprite, "offset:y", SPRITE_OFFSET_Y - BOB_HEIGHT, step_time / 2)
	bob.tween_property(_sprite, "offset:y", SPRITE_OFFSET_Y, step_time / 2)
	await tween.finished
	_moving = false
	stepped.emit(cell)
	_try_step()  # trzymany klawisz: idź dalej bez przerwy na klatkę


func _set_facing(dir: Vector2i) -> void:
	facing = dir
	_sprite.texture = TEXTURES[dir]


func _cell_to_position(c: Vector2i) -> Vector2:
	return Vector2(c * TILE_SIZE) + Vector2.ONE * TILE_SIZE / 2.0


func _fit_camera_to_map() -> void:
	if ground == null:
		return
	var rect := ground.get_used_rect()
	_camera.limit_left = rect.position.x * TILE_SIZE
	_camera.limit_top = rect.position.y * TILE_SIZE
	_camera.limit_right = rect.end.x * TILE_SIZE
	_camera.limit_bottom = rect.end.y * TILE_SIZE
