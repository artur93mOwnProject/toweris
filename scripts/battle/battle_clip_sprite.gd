class_name BattleClipSprite
extends Sprite2D
## Jedna warstwa klipsa (BattleClip) na mapie: gra klatki mimo pauzy świata i znika po `length()`,
## chyba że `endless` (pocisk: znika, gdy doleci). Rysowana w prawo; `mirrored` odbija ją w lewo.

var endless := false

var _clip: BattleClip
var _age := 0.0


func _init(clip: BattleClip, strip: Texture2D, mirrored := false) -> void:
	_clip = clip
	texture = strip
	hframes = clip.frames
	centered = false
	modulate = clip.tint
	flip_h = mirrored
	var width := strip.get_width() / clip.frames
	offset = -Vector2(width - 1 - clip.anchor.x if mirrored else clip.anchor.x, clip.anchor.y)
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	_age += delta
	if not endless and _age >= _clip.length():
		queue_free()
		return
	frame = _clip.frame_at(_age)
