class_name MonsterLook
extends RefCounted
## Wygląd potwora z klatek animacji (SpriteFrames w data/sprites/), wspólny dla mapy i walki:
## animacja spoczynku `idle` (pętla), opcjonalne `land` (wyskok z zasadzki) i oddech.

const IDLE := &"idle"
const LAND := &"land"


## Puszcza spoczynek od losowego miejsca, żeby kilka slime'ów nie skakało równo.
static func play_idle(sprite: AnimatedSprite2D, rng: RandomNumberGenerator) -> void:
	sprite.play(IDLE)
	var count := sprite.sprite_frames.get_frame_count(IDLE)
	sprite.set_frame_and_progress(rng.randi() % count, rng.randf())


## Czy potwór ma animację lądowania (wyskok z zasadzki).
static func can_land(frames: SpriteFrames) -> bool:
	return frames != null and frames.has_animation(LAND) and not frames.get_animation_loop(LAND)
