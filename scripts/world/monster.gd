class_name Monster
extends Node2D
## Potwór na mapie: krąży losowo po kratkach w pobliżu swojego miejsca startu, z dala od ścian (WanderRule).
## Gdy spróbuje wejść na bohatera, zgłasza spotkanie (encountered).
## Potwór fabularny (strażnik, boss) może być ukryty i pojawiać się tylko w zasadzce (`ambush_only`, Ambush)
## i znikać na zawsze po pokonaniu (`defeat_flag`, ustawia ją FloorMap).

signal encountered(monster: Monster)

const DIRS := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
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

@export var companions: Array[PackedScene] = []  ## dołączają do walki; na mapie widać tylko tego potwora

@export_group("Fabuła")
@export var ambush_only := false  ## ukryty na mapie; pokazuje go tylko zasadzka (Ambush)
@export var defeat_flag := ""  ## ustawiana po wygranej walce (po próbie zawsze); potem potwór już nie wraca na mapę
@export var spar := false  ## walka na próbę: przegrana nic nie kosztuje (Spar)
## Próba kandydata: walka na próbę sam na sam, bez ucieczki i bez plecaka; `defeat_flag` tylko po wygranej (FightTerms).
@export var trial := false
@export var forgiving := false  ## cała drużyna, przegrana nic nie kosztuje (FightTerms)
@export var defeat_dialogue: Dialogue  ## kwestia po wygranej walce z tym potworem (opcjonalna)

var cell := Vector2i.ZERO
var home := Vector2i.ZERO

## Funkcja (flag: String) -> bool; w grze Game.has_flag, w testach można podmienić przed _ready.
var has_flag := Callable()

var _moving := false
var _pause := 0.0
var _rng := RandomNumberGenerator.new()
var _sprite_offset_y := 0.0  # przesunięcie sprite'a w spoczynku (podskok przy kroku wraca do niego)

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	add_to_group("monsters")
	cell = Grid.to_cell(position)
	home = cell
	position = Grid.to_position(cell)
	_rng.randomize()
	_pause = _rng.randf_range(pause_min, pause_max)
	_sprite_offset_y = _sprite.offset.y
	MonsterLook.play_idle(_sprite, _rng)
	if stats:
		Breathing.start(_sprite, stats.breathing)
	if not has_flag.is_valid():
		has_flag = Game.has_flag
	if not defeat_flag.is_empty() and has_flag.call(defeat_flag):
		vanish()
		queue_free()
	elif ambush_only:
		vanish()


## Czy potwór jest na mapie (blokuje drogę, może zacząć walkę).
func is_present() -> bool:
	return is_in_group("monsters")


## Pokazuje ukrytego potwora na kratce `c` (np. wyskakuje w zasadzce); tam jest też jego nowy dom.
func appear_at(c: Vector2i) -> void:
	cell = c
	home = c
	position = Grid.to_position(c)
	show()
	set_process(true)
	add_to_group("monsters")


## Wyskok z zasadzki: potwór spada z góry i ląduje (animacja `land`, jeśli ją ma), potem wraca do spoczynku.
## Gra też w pauzie świata, bo zasadzka zatrzymuje bohatera.
func land() -> void:
	if not MonsterLook.can_land(_sprite.sprite_frames):
		return
	_sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	_sprite.play(MonsterLook.LAND)
	await _sprite.animation_finished
	_sprite.process_mode = Node.PROCESS_MODE_INHERIT
	MonsterLook.play_idle(_sprite, _rng)


## Chowa potwora: nie blokuje ruchu, nie krąży i nie zaczyna walki.
func vanish() -> void:
	remove_from_group("monsters")
	hide()
	set_process(false)


## Potwór stoi przez `seconds` sekund (np. po ucieczce bohatera, żeby nie zaczął od razu nowej walki).
func rest(seconds: float) -> void:
	_pause = seconds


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
	return WanderRule.may_step(cell, target, _is_free)


func _is_free(c: Vector2i) -> bool:
	return Grid.is_walkable(get_tree(), ground, obstacles, c)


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
	bob.tween_property(_sprite, "offset:y", _sprite_offset_y - BOB_HEIGHT, step_time / 2)
	bob.tween_property(_sprite, "offset:y", _sprite_offset_y, step_time / 2)
	await tween.finished
	_moving = false
