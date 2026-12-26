class_name Motion
extends RefCounted
## Ruchy w walce wspólne dla bohatera i potworów: nazwy animacji w SpriteFrames i ich czas.
## Każdy ruch jest opcjonalny: postać bez danej animacji po prostu stoi.

const ATTACK := &"attack"
const HEAVY := &"heavy"  ## potężny zamach oburącz (tylko z bronią)
const HURT := &"hurt"
const DEFEAT := &"defeat"
const CAST := &"cast"
const GUARD := &"guard"
const VICTORY := &"victory"

const REACH := 0.45  ## w tej części ciosu (albo rzucania ognia) dosięga on celu
const FALLBACK := {HEAVY: ATTACK}  ## czym zastąpić ruch, którego postać nie ma
const HELD: Array[StringName] = [DEFEAT, GUARD, VICTORY]  ## po tych ruchach postać zostaje w ostatniej klatce


## Czy klatki mają ten ruch (gra raz, bez pętli).
static func exists(frames: SpriteFrames, animation: StringName) -> bool:
	return frames != null and frames.has_animation(animation) and not frames.get_animation_loop(animation)


## Ile sekund trwa ruch (0, gdy go nie ma).
static func length(frames: SpriteFrames, animation: StringName) -> float:
	if not exists(frames, animation):
		return 0.0
	return frames.get_frame_count(animation) / frames.get_animation_speed(animation)


## Nazwa animacji ruchu w danym kierunku (np. attack_west); bez tego kierunku przodem, bez ruchu pusta.
static func directed(frames: SpriteFrames, motion: StringName, direction: String) -> StringName:
	for side: String in [direction, "south"]:
		var animation := StringName("%s_%s" % [motion, side])
		if exists(frames, animation):
			return animation
	return &""


## Pierwszy zestaw klatek z `sources` (broń, potem gołe ręce), który ma ten ruch, a gdy żaden go nie ma,
## to z ruchem zastępczym (FALLBACK). Zwraca [SpriteFrames, nazwa animacji] albo pustą tablicę.
static func find(sources: Array[SpriteFrames], motion: StringName, direction: String) -> Array:
	for frames in sources:
		var animation := directed(frames, motion, direction)
		if not animation.is_empty():
			return [frames, animation]
	return find(sources, FALLBACK[motion], direction) if FALLBACK.has(motion) else []
