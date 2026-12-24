class_name BattleBackdrop
extends Node2D
## Tło walki na mapie: przyciemnia cały ekran mapy (walczący stoją nad nim) i rysuje jasną elipsę areny
## pod ich stopami, żeby walka była centrum ekranu. Rysuje w pikselach mapy (rzędy całych pikseli).

const COLOR_DIM := Color(0.03, 0.04, 0.09, 0.55)
const COLOR_ARENA := Color(1.0, 0.93, 0.75, 0.13)
const ARENA_RADIUS := Vector2i(128, 20)
const ARENA_RADIUS_VERTICAL := Vector2i(64, 72)  ## walka w pionie
const MARGIN := 32.0  ## zapas poza ekranem na wstrząs kamery
const FADE_TIME := 0.3

var _rect := Rect2()
var _arena := Vector2.ZERO
var _radius := ARENA_RADIUS


## Pokazuje przyciemnienie ekranu o środku `center` i rozmiarze `view`; elipsa areny w punkcie `stage`
## (`vertical` = strony stoją jedna nad drugą).
func show_at(center: Vector2, view: Vector2, stage: Vector2, vertical := false) -> void:
	_radius = ARENA_RADIUS_VERTICAL if vertical else ARENA_RADIUS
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
	for y in range(-_radius.y, _radius.y + 1):
		var part := 1.0 - pow(float(y) / _radius.y, 2.0)
		var half := roundi(_radius.x * sqrt(part))
		draw_rect(Rect2(_arena.x - half, _arena.y + y, half * 2, 1), COLOR_ARENA)
