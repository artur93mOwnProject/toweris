class_name Fighter
extends Node2D
## Postać rysowana z klatek w 4 kierunkach, która umie walczyć na mapie: stoi, biegnie do punktu, wykonuje ruchy
## walki z bronią albo bez. Wspólne dla bohatera (Hero) i sojusznika, który dołącza w trakcie walki (GuestFighter).
## Scena ma dziecko `Sprite` (Sprite2D) i `Shadow`.

const DIRECTION_NAMES := {
	Vector2i.UP: "north",
	Vector2i.DOWN: "south",
	Vector2i.LEFT: "west",
	Vector2i.RIGHT: "east",
}
const IDLE := "idle_"  ## animacje w `frames`: idle_south, walk_south, ...
const WALK := "walk_"
const RUN := "run_"  ## bieg: domyślny sposób poruszania się (Shift = chód)

@export var frames: SpriteFrames  ## postawa i chód w 4 kierunkach, np. data/sprites/hero_frames.tres (bieg opcjonalny)
@export var battle_frames: SpriteFrames  ## ruchy w walce (Motion) w kierunkach: attack_west, hurt_north...; puste = stoi

var facing := Vector2i.DOWN

var _moving := false
var _gait := RUN  # prefiks animacji bieżącego kroku (walk_ / run_)
var _walk: WalkCycle
var _look: SpriteFrames  # klatki rysowane teraz (bohater na mapie świata ma inne niż w walce)
var _weapon: SpriteFrames  # postawa i ruchy z bronią w ręku (hold), tylko w walce
var _motion: Tween  # ruch walki w toku (play_motion)

@onready var _sprite: Sprite2D = $Sprite


## Ustawia kierunek patrzenia (np. po przejściu na nową mapę).
func face(dir: Vector2i) -> void:
	_set_facing(dir)


## Bieg w walce, poza kratkami: postać biegnie do punktu `target` (globalnie, piksele mapy) z animacją
## biegu (`gait` = WALK: chodu), `speed` pikseli na sekundę. Działa też w pauzie świata (walka ją włącza).
func run_to(target: Vector2, speed: float, gait := RUN) -> void:
	var start := global_position
	var distance := start.distance_to(target)
	if distance < 1.0:
		return
	var delta := target - start
	_stop_motion()
	_moving = true
	_gait = gait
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


## Broń w ręku do końca walki: postawa, bieg i ruchy biorą się z jej klatek (Item.battle_frames), a czego
## w nich nie ma, to z gołych rąk. null = puste ręce.
func hold(weapon_frames: SpriteFrames) -> void:
	_weapon = weapon_frames
	_stand()


## Postawa bez broni (miniatura w kolejce tur: ostrze nie przesuwa głowy).
func unarmed_texture() -> Texture2D:
	return frames.get_frame_texture(IDLE + DIRECTION_NAMES[facing], 0)


## Ruch walki w kierunku patrzenia, z bronią w ręku, jeśli ma ona ten ruch; potem postać
## znowu stoi (po ruchach z Motion.HELD zostaje w ostatniej klatce, aż coś innego ją ruszy).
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


## Koniec pozy (np. obrony): postać wraca do zwykłej postawy.
func relax() -> void:
	_stand()


func _start_walk_cycle() -> void:
	_walk = WalkCycle.new(_look.get_frame_count(WALK + DIRECTION_NAMES[Vector2i.DOWN]))


func _show_walk_frame(progress: float) -> void:
	_sprite.texture = _look_texture(_gait, _walk.frame_at(progress))


## Klatka postawy albo biegu, z bronią, jeśli ją trzyma.
func _look_texture(prefix: String, frame: int) -> Texture2D:
	var animation := StringName(prefix + DIRECTION_NAMES[facing])
	var source := _weapon if _weapon and _weapon.has_animation(animation) else _look
	if not source.has_animation(animation):
		animation = StringName(WALK + DIRECTION_NAMES[facing])  # mieszkaniec nie ma biegu
	return source.get_frame_texture(animation, frame)


func _stop_motion() -> void:
	if _motion:
		_motion.kill()
	_motion = null


## Postać stoi: postawa w kierunku patrzenia, chód zacznie się od pierwszej klatki.
func _stand() -> void:
	_stop_motion()
	_walk.reset()
	_sprite.texture = _look_texture(IDLE, 0)


func _set_facing(dir: Vector2i) -> void:
	facing = dir
	if not _moving:
		_stand()
