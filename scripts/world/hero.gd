class_name Hero
extends Fighter
## Bohater na mapie: chodzi po kratkach (1 krok = 1 kafelek 16 px).
## Nie wejdzie na kafelek z warstwy Obstacles ani poza warstwę Ground.

signal step_started(cell: Vector2i)  # bohater rusza na kratkę `cell` (krok jeszcze trwa)
signal stepped(cell: Vector2i)
signal encountered(monster: Monster)  # bohater wszedł na potwora
signal bumped(cell: Vector2i)  # bohater próbował wejść na zablokowaną kratkę
signal interacted(cell: Vector2i)  # klawisz akcji (Enter): kratka, na którą bohater patrzy
signal menu_requested  # Esc: gracz chce otworzyć menu
signal map_requested  # M: gracz chce zobaczyć mapę

const ACTIONS := {
	"move_up": Vector2i.UP,
	"move_down": Vector2i.DOWN,
	"move_left": Vector2i.LEFT,
	"move_right": Vector2i.RIGHT,
}
const HOP_TIME := 0.25
const HOP_HEIGHT := 8.0  ## piksele w najwyższym punkcie skoku

@export var step_time := 0.27  ## chód (przytrzymany Shift): ok. 60 px/s, przy 60 kl./s o 1 px na klatkę, ruch płynny (bez szarpania)
@export var run_step_time := 0.2  ## bieg (domyślny): 80 px/s; pełny cykl biegu to 2 kroki (0,4 s), szybciej ręce i nogi machają nienaturalnie
@export var ground: TileMapLayer
@export var obstacles: TileMapLayer
@export_group("Mapa świata")
@export var map_frames: SpriteFrames  ## mały bohater na mapie świata; puste = `frames` także na mapie
@export var map_offset := Vector2.ZERO  ## przesunięcie sprite'a dla `map_frames` (stopy na pozycji węzła)
@export var map_shadow := Vector2i.ZERO  ## cień pod małym bohaterem

var cell := Vector2i.ZERO

var _duration := 0.2  # czas bieżącego kroku (chód albo bieg)
var _full_offset := Vector2.ZERO
var _full_shadow := Vector2i.ZERO
var _held: Array[Vector2i] = []  # wciśnięte kierunki, ostatnio wciśnięty na początku

@onready var _camera: Camera2D = $Camera
@onready var _shadow: DropShadow = $Shadow


func _ready() -> void:
	add_to_group("hero")
	_full_offset = _sprite.offset
	_full_shadow = _shadow.size
	set_battle_look(false)
	cell = Grid.to_cell(position)
	position = Grid.to_position(cell)
	_set_facing(facing)
	_fit_camera_to_map()


func is_moving() -> bool:
	return _moving


## Czas bieżącego (albo ostatniego) kroku: towarzysz idzie w tym samym tempie.
func step_length() -> float:
	return _duration


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and not _moving:
		get_viewport().set_input_as_handled()
		interacted.emit(cell + facing)
		return
	if event.is_action_pressed("ui_cancel") and not _moving:
		get_viewport().set_input_as_handled()
		menu_requested.emit()
		return
	if event.is_action_pressed("map") and not _moving:
		get_viewport().set_input_as_handled()
		map_requested.emit()
		return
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


## Przenosi bohatera od razu na kratkę (wejście na mapę, teleport, testy); `lift` = piksele nad podłogą (schody).
func place_at(c: Vector2i, lift := 0) -> void:
	cell = c
	position = Grid.to_position(c) + Vector2.UP * lift
	var shift := Doorway.shift_on_map(get_tree(), c) if is_inside_tree() else 0
	_sprite.position.x = shift
	_shadow.position.x = shift


## Zapomina wciśnięte kierunki: bohater nie idzie dalej sam (po walce, dialogu, przejściu).
func release_keys() -> void:
	_held.clear()


func can_enter(target: Vector2i) -> bool:
	return Grid.is_walkable(get_tree(), ground, obstacles, target)


func _try_step() -> void:
	var dir := _current_direction()
	if dir == Vector2i.ZERO:
		return
	facing = dir  # bez _stand(): w trakcie marszu cykl chodu leci dalej (nogi na zmianę)
	var monster := _monster_at(cell + dir)
	if monster:
		_stand()
		release_keys()  # po walce bohater nie rusza sam dalej
		encountered.emit(monster)
	elif can_enter(cell + dir):
		_step(dir)
	else:
		_stand()
		bumped.emit(cell + dir)


func _monster_at(target: Vector2i) -> Monster:
	for m: Monster in get_tree().get_nodes_in_group("monsters"):
		if m.occupies(target):
			return m
	return null


func _current_direction() -> Vector2i:
	# Odfiltruj klawisze puszczone, gdy okno nie miało fokusu.
	_held = _held.filter(func(d: Vector2i) -> bool: return Input.is_action_pressed(ACTIONS.find_key(d)))
	return _held[0] if not _held.is_empty() else Vector2i.ZERO


## Scenka na schodach: bohater idzie trasą `dirs` (pojedyncze kroki, bez kolizji i przejść) i przy wejściu
## (`entering`) ciemnieje i znika w głębi schodów, a przy przybyciu wyłania się z nich (StairWalk).
## `lifts`: wysokość nad podłogą na starcie i po każdym kroku (wchodzenie po stopniach); pusta = płasko.
func walk(dirs: Array[Vector2i], entering: bool, lifts: Array[int] = []) -> void:
	_moving = true
	_duration = step_time  # schody zawsze chodem
	_gait = WALK
	release_keys()
	for i in dirs.size():
		facing = dirs[i]
		cell += dirs[i]
		var tween := _move_tween(lifts[i + 1] if i + 1 < lifts.size() else 0)
		tween.tween_property(self, "modulate", StairWalk.tint(i + 1, dirs.size(), entering), step_time)
		await tween.finished
		_walk.next_step()
	_moving = false
	_stand()


## Jeden krok w scence (StagedScene), także w pauzie świata; bez kolizji i przejść.
func stroll(direction: Vector2i, time: float) -> void:
	_moving = true
	release_keys()
	_duration = time
	_gait = WALK
	facing = direction
	cell += direction
	await _move_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).finished
	_walk.next_step()
	_moving = false


## Staje twarzą w stronę `direction` (koniec scenki).
func stand(direction: Vector2i) -> void:
	facing = direction
	_stand()


## Odskok na kratkę `target` łukiem, bez zmiany kierunku patrzenia (np. przed potworem z zasadzki).
## Działa też w pauzie świata.
func hop_to(target: Vector2i) -> void:
	if target == cell:
		return
	_moving = true
	release_keys()
	var start := position
	var end := Grid.to_position(target)
	var ground_y := _sprite.position.y
	cell = target
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_method(func(progress: float) -> void:
		position = start.lerp(end, progress).round()
		_sprite.position.y = ground_y - roundf(sin(progress * PI) * HOP_HEIGHT), 0.0, 1.0, HOP_TIME)
	await tween.finished
	_moving = false


## Czas jednego kroku: bohater domyślnie biegnie, przytrzymany Shift (`walking`) zwalnia do chodu.
static func step_duration(walking: bool, walk_time: float, run_time: float) -> float:
	return walk_time if walking else run_time


func _step(dir: Vector2i) -> void:
	var walking := Input.is_action_pressed("walk_slow")
	_duration = step_duration(walking, step_time, run_step_time)
	_gait = WALK if walking else RUN
	_moving = true
	cell += dir
	step_started.emit(cell)
	await _move_tween().finished
	_moving = false
	_walk.next_step()
	stepped.emit(cell)
	_try_step()  # trzymany klawisz: idź dalej bez przerwy na klatkę
	if not _moving:
		_stand()


## Krok na bieżącą kratkę `cell` (`lift` pikseli nad podłogą): przesunięcie i klatki chodu
## (równolegle można dodać inne zmiany).
func _move_tween(lift := 0) -> Tween:
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position", Grid.to_position(cell) + Vector2.UP * lift, _duration)
	tween.tween_method(_show_walk_frame, 0.0, 1.0, _duration)
	var shift := Doorway.shift_on_map(get_tree(), cell, facing.x == 0)
	for part: Node2D in [_sprite, _shadow]:
		tween.tween_property(part, "position:x", float(shift), _duration)
	return tween


## W walce mały bohater z mapy świata zmienia się w pełnowymiarowego (i z powrotem po walce).
func set_battle_look(in_battle: bool) -> void:
	var small := map_frames != null and not in_battle
	_look = map_frames if small else frames
	_weapon = null
	_sprite.offset = map_offset if small else _full_offset
	_shadow.size = map_shadow if small else _full_shadow
	_start_walk_cycle()
	_stand()


func _fit_camera_to_map() -> void:
	if ground == null:
		return
	var used := ground.get_used_rect()
	var map := Rect2i(used.position * Grid.TILE_SIZE, used.size * Grid.TILE_SIZE)
	var rect := CameraLimits.fit(map, get_viewport_rect().size)
	_camera.limit_left = rect.position.x
	_camera.limit_top = rect.position.y
	_camera.limit_right = rect.end.x
	_camera.limit_bottom = rect.end.y
