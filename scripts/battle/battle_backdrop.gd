class_name BattleBackdrop
extends Node2D
## Tło walki na mapie: przyciemnia cały ekran mapy (walczący stoją nad nim) i rysuje jasną elipsę areny
## pod ich stopami, żeby walka była centrum ekranu. Rysuje w pikselach mapy (rzędy całych pikseli).

const COLOR_DIM := Color(0.03, 0.04, 0.09, 0.55)
const COLOR_ARENA := Color(1.0, 0.93, 0.75, 0.13)
const ARENA_RADIUS := Vector2i(128, 20)
const MARGIN := 32.0  ## zapas poza ekranem na wstrząs kamery
const FADE_TIME := 0.3

var _rect := Rect2()
var _arena := Vector2.ZERO


## Pokazuje przyciemnienie ekranu o środku `center` i rozmiarze `view`; elipsa areny w punkcie `stage`.
func show_at(center: Vector2, view: Vector2, stage: Vector2) -> void:
	_rect = Rect2(center - view / 2.0 - Vector2.ONE * MARGIN, view + Vector2.ONE * MARGIN * 2.0)
	_arena = stage.round()
	queue_redraw()
	await _fade(1.0)


func hide_away() -> void:
	await _fade(0.0)


func _fade(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", alpha, FADE_TIME)
	await tween.finished


func _draw() -> void:
	draw_rect(_rect, COLOR_DIM)
	for y in range(-ARENA_RADIUS.y, ARENA_RADIUS.y + 1):
		var part := 1.0 - pow(float(y) / ARENA_RADIUS.y, 2.0)
		var half := roundi(ARENA_RADIUS.x * sqrt(part))
		draw_rect(Rect2(_arena.x - half, _arena.y + y, half * 2, 1), COLOR_ARENA)
