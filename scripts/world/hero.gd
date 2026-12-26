class_name Hero
extends Node2D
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
const DIRECTION_NAMES := {
	Vector2i.UP: "north",
	Vector2i.DOWN: "south",
	Vector2i.LEFT: "west",
	Vector2i.RIGHT: "east",
}
const IDLE := "idle_"  ## animacje w `frames`: idle_south, walk_south, ...
const WALK := "walk_"
const RUN := "run_"  ## bieg: domyślny sposób poruszania się (Shift = chód)
const HOP_TIME := 0.25
const HOP_HEIGHT := 8.0  ## piksele w najwyższym punkcie skoku

@export var step_time := 0.27  ## chód (przytrzymany Shift): ok. 60 px/s, przy 60 kl./s o 1 px na klatkę, ruch płynny (bez szarpania)
@export var run_step_time := 0.2  ## bieg (domyślny): 80 px/s; pełny cykl biegu to 2 kroki (0,4 s), szybciej ręce i nogi machają nienaturalnie
@export var frames: SpriteFrames  ## postawa i chód w 4 kierunkach (data/sprites/hero_frames.tres)
@export var battle_frames: SpriteFrames  ## ruchy w walce (Motion) w kierunkach: attack_west, hurt_north...; puste = stoi
@export var ground: TileMapLayer
@export var obstacles: TileMapLayer
@export_group("Mapa świata")
@export var map_frames: SpriteFrames  ## mały bohater na mapie świata; puste = `frames` także na mapie
@export var map_offset := Vector2.ZERO  ## przesunięcie sprite'a dla `map_frames` (stopy na pozycji węzła)
@export var map_shadow := Vector2i.ZERO  ## cień pod małym bohaterem

var cell := Vector2i.ZERO
var facing := Vector2i.DOWN

var _moving := false
var _duration := 0.2  # czas bieżącego kroku (chód albo bieg)
var _gait := RUN  # prefiks animacji bieżącego kroku (walk_ / run_)
var _walk: WalkCycle
var _look: SpriteFrames  # klatki rysowane teraz: map_frames na mapie świata, w walce zawsze frames
var _weapon: SpriteFrames  # postawa i ruchy z bronią w ręku (hold), tylko w walce
var _full_offset := Vector2.ZERO
var _full_shadow := Vector2i.ZERO
var _motion: Tween  # ruch walki w toku (play_motion)
var _held: Array[Vector2i] = []  # wciśnięte kierunki, ostatnio wciśnięty na początku

@onready var _sprite: Sprite2D = $Sprite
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


## Ustawia kierunek patrzenia (np. po przejściu na nową mapę).
func face(dir: Vector2i) -> void:
	_set_facing(dir)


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


## Bieg w walce, poza kratkami: bohater biegnie do punktu `target` (globalnie, piksele mapy) z animacją
## chodu, `speed` pikseli na sekundę. Działa też w pauzie świata (walka ją włącza); `cell` się nie zmienia.
func run_to(target: Vector2, speed: float) -> void:
	var start := global_position
	var distance := start.distance_to(target)
	if distance < 1.0:
		return
	var delta := target - start
	_stop_motion()
	_moving = true
	_gait = RUN
	facing = Vector2i(signi(roundi(delta.x)), 0) if absf(delta.x) >= absf(delta.y) else Vector2i(0, signi(roundi(delta.y)))
	var steps := maxi(1, roundi(distance / Grid.TILE_SIZE))
	var step_duration := distance / speed / steps
	for i in steps:
		var tween := create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(self, "global_position", start.lerp(target, (i + 1.0) / steps).round(), step_duration)
		tween.tween_method(_show_walk_frame, 0.0, 1.0, step_duration)
		await tween.finished
		_walk.next_step()
	_moving = false
	_stand()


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
	return tween


func _show_walk_frame(progress: float) -> void:
	_sprite.texture = _look_texture(_gait, _walk.frame_at(progress))


## W walce mały bohater z mapy świata zmienia się w pełnowymiarowego (i z powrotem po walce).
func set_battle_look(in_battle: bool) -> void:
	var small := map_frames != null and not in_battle
	_look = map_frames if small else frames
	_weapon = null
	_sprite.offset = map_offset if small else _full_offset
	_shadow.size = map_shadow if small else _full_shadow
	_walk = WalkCycle.new(_look.get_frame_count(WALK + DIRECTION_NAMES[Vector2i.DOWN]))
	_stand()


## Broń w ręku do końca walki: postawa, bieg i ruchy biorą się z jej klatek (Item.battle_frames), a czego
## w nich nie ma, to z gołych rąk. null = puste ręce.
func hold(weapon_frames: SpriteFrames) -> void:
	_weapon = weapon_frames
	_stand()


## Postawa bez broni (miniatura w kolejce tur: ostrze nie przesuwa głowy).
func unarmed_texture() -> Texture2D:
	return frames.get_frame_texture(IDLE + DIRECTION_NAMES[facing], 0)


## Klatka postawy albo biegu, z bronią, jeśli ją trzyma.
func _look_texture(prefix: String, frame: int) -> Texture2D:
	var animation := StringName(prefix + DIRECTION_NAMES[facing])
	var source := _weapon if _weapon and _weapon.has_animation(animation) else _look
	return source.get_frame_texture(animation, frame)


## Ruch walki w kierunku patrzenia, z bronią w ręku, jeśli ma ona ten ruch; potem bohater
## znowu stoi (po ruchach z Motion.HELD zostaje w ostatniej klatce, aż coś innego go ruszy).
## Zwraca czas trwania (0 = nie ma tego ruchu).
func play_motion(motion: StringName) -> float:
	var found := Motion.find([_weapon, battle_frames] as Array[SpriteFrames], motion, DIRECTION_NAMES[facing])
	if found.is_empty():
		return 0.0
	var clip: SpriteFrames = found[0]
	var animation: StringName = found[1]
	_stop_motion()
	_motion = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	var last := clip.get_frame_count(animation) - 1
	_motion.tween_method(func(t: float) -> void:
		_sprite.texture = clip.get_frame_texture(animation, mini(floori(t), last)),
		0.0, last + 1.0, Motion.length(clip, animation))
	if not Motion.HELD.has(motion):
		_motion.tween_callback(_stand)
	return Motion.length(clip, animation)


## Koniec pozy (np. obrony): bohater wraca do zwykłej postawy.
func relax() -> void:
	_stand()


func _stop_motion() -> void:
	if _motion:
		_motion.kill()
	_motion = null


## Bohater stoi: postawa w kierunku patrzenia, chód zacznie się od pierwszej klatki.
func _stand() -> void:
	_stop_motion()
	_walk.reset()
	_sprite.texture = _look_texture(IDLE, 0)


func _set_facing(dir: Vector2i) -> void:
	facing = dir
	if not _moving:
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
