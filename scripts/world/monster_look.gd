class_name MonsterLook
extends RefCounted
## Wygląd potwora z klatek animacji (SpriteFrames w data/sprites/), wspólny dla mapy i walki:
## animacja spoczynku `idle` (pętla), opcjonalne `land` (wyskok z zasadzki)
## i ruchy walki z Motion (`attack`, `hurt`, `defeat`).

const IDLE := &"idle"
const LAND := &"land"
const STAND_META := &"stand"  ## poza, do której sprite wraca po ruchu walki (stand)


## Puszcza spoczynek od losowego miejsca, żeby kilka slime'ów nie skakało równo.
static func play_idle(sprite: AnimatedSprite2D, rng: RandomNumberGenerator) -> void:
	sprite.play(IDLE)
	var count := sprite.sprite_frames.get_frame_count(IDLE)
	sprite.set_frame_and_progress(rng.randi() % count, rng.randf())


## Czy potwór ma animację lądowania (wyskok z zasadzki).
static func can_land(frames: SpriteFrames) -> bool:
	return frames != null and frames.has_animation(LAND) and not frames.get_animation_loop(LAND)


## Gra ruch walki raz; potem wraca spoczynek, chyba że to ruch z Motion.HELD (pokonany zostaje na ziemi).
## Nowy ruch może przerwać poprzedni. Zwraca czas trwania (0 = potwór nie ma tego ruchu).
static func play_motion(sprite: AnimatedSprite2D, motion: StringName) -> float:
	if not Motion.exists(sprite.sprite_frames, motion):
		return 0.0
	var back := _back_to_stand.bind(sprite)
	if sprite.animation_finished.is_connected(back):
		sprite.animation_finished.disconnect(back)
	sprite.play(motion)
	if not Motion.HELD.has(motion):
		sprite.animation_finished.connect(back, CONNECT_ONE_SHOT)
	return Motion.length(sprite.sprite_frames, motion)


## Zmienia pozę stania; trwający ruch walki najpierw się kończy.
static func stand(sprite: AnimatedSprite2D, pose: StringName) -> void:
	var before: StringName = sprite.get_meta(STAND_META, IDLE)
	if before == pose:
		return
	sprite.set_meta(STAND_META, pose)
	if sprite.animation == before or not sprite.is_playing():
		sprite.play(pose)


static func _back_to_stand(sprite: AnimatedSprite2D) -> void:
	sprite.play(sprite.get_meta(STAND_META, IDLE))
