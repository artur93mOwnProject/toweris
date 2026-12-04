class_name Monster
extends Node2D
## Potwór na mapie: krąży losowo po kratkach w pobliżu swojego miejsca startu.
## Gdy spróbuje wejść na bohatera, zgłasza spotkanie (encountered).

signal encountered(monster: Monster)

const DIRS := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const SPRITE_OFFSET_Y := -8.0
const BOB_HEIGHT := 2.0

@export var stats: BattlerStats  # statystyki w walce (data/battlers/)
@export var wander := true
@export var footprint := Vector2i.ONE  # kratki zajmowane przez dużego potwora (szerokość nieparzysta, w górę od `cell`)
@export var wander_radius := 3  # jak daleko (w kratkach) odchodzi od miejsca startu
@export var step_time := 0.3
@export var pause_min := 0.8  # przerwa między krokami (s)
@export var pause_max := 2.0
@export var ground: TileMapLayer
@export var obstacles: TileMapLayer

var cell := Vector2i.ZERO
var home := Vector2i.ZERO

var _moving := false
var _pause := 0.0
var _rng := RandomNumberGenerator.new()

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group("monsters")
	cell = Grid.to_cell(position)
	home = cell
	position = Grid.to_position(cell)
	_rng.randomize()
	_pause = _rng.randf_range(pause_min, pause_max)


func _process(delta: float) -> void:
	if _moving or not wander:
		return
	_pause -= delta
	if _pause > 0.0:
		return
	_pause = _rng.randf_range(pause_min, pause_max)
	var dir: Vector2i = DIRS[_rng.randi() % DIRS.size()]
	var target := cell + dir
	var hero := get_tree().get_first_node_in_group("hero") as Hero
	if hero and hero.cell == target:
		encountered.emit(self)
	elif _can_enter(target):
		_step(target)


func _can_enter(target: Vector2i) -> bool:
	if (target - home).length() > wander_radius:
		return false
	for other: Monster in get_tree().get_nodes_in_group("monsters"):
		if other != self and other.occupies(target):
			return false
	return Grid.is_walkable(get_tree(), ground, obstacles, target)


## Czy potwór zajmuje kratkę `c` (duży potwór zajmuje kilka kratek).
func occupies(c: Vector2i) -> bool:
	return Grid.covers(cell, Grid.centered_footprint(footprint), c)


func _step(target: Vector2i) -> void:
	_moving = true
	if target.x != cell.x:
		_sprite.flip_h = target.x < cell.x
	cell = target  # rezerwuje kratkę od razu, żeby nikt inny na nią nie wszedł
	var tween := create_tween()
	tween.tween_property(self, "position", Grid.to_position(cell), step_time)
	var bob := create_tween()
	bob.tween_property(_sprite, "offset:y", SPRITE_OFFSET_Y - BOB_HEIGHT, step_time / 2)
	bob.tween_property(_sprite, "offset:y", SPRITE_OFFSET_Y, step_time / 2)
	await tween.finished
	_moving = false
