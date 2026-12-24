class_name MonsterLook
extends RefCounted
## Wygląd potwora z klatek animacji (SpriteFrames w data/sprites/), wspólny dla mapy i walki:
## animacja spoczynku `idle` (pętla), opcjonalne `land` (wyskok z zasadzki) i `attack` (cios w walce).

const IDLE := &"idle"
const LAND := &"land"
const ATTACK := &"attack"
const ATTACK_REACH := 0.45  ## w tej części animacji ataku cios dosięga celu


## Puszcza spoczynek od losowego miejsca, żeby kilka slime'ów nie skakało równo.
static func play_idle(sprite: AnimatedSprite2D, rng: RandomNumberGenerator) -> void:
	sprite.play(IDLE)
	var count := sprite.sprite_frames.get_frame_count(IDLE)
	sprite.set_frame_and_progress(rng.randi() % count, rng.randf())


## Czy potwór ma animację lądowania (wyskok z zasadzki).
static func can_land(frames: SpriteFrames) -> bool:
	return frames != null and frames.has_animation(LAND) and not frames.get_animation_loop(LAND)


## Czy potwór ma animację ciosu (gra raz, potem wraca spoczynek).
static func can_attack(frames: SpriteFrames) -> bool:
	return frames != null and frames.has_animation(ATTACK) and not frames.get_animation_loop(ATTACK)


## Po ilu sekundach animacji ciosu trafia on w cel.
static func reach_time(frames: SpriteFrames) -> float:
	return frames.get_frame_count(ATTACK) / frames.get_animation_speed(ATTACK) * ATTACK_REACH


## Gra animację ciosu, a po niej znowu spoczynek.
static func play_attack(sprite: AnimatedSprite2D) -> void:
	sprite.play(ATTACK)
	sprite.animation_finished.connect(sprite.play.bind(IDLE), CONNECT_ONE_SHOT)
