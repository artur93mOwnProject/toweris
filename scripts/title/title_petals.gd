class_name TitlePetals
extends Node2D
## Płatki niesione wiatrem przez ekran tytułowy. Ruch wynika z czasu i numeru płatka, bez losowania co klatkę.

const VIEW := Vector2(480, 270)
const COUNT := 16
const MARGIN := 12.0  ## płatek znika i wraca poza ekranem
const WIND := Vector2(-15, 8)  ## piksele na sekundę
const SWAY := 7.0
const COLORS: Array[Color] = [Color("ffd9e2"), Color("f7b3c6"), Color("fff1ea")]

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for i in COUNT:
		var pace := 0.7 + 0.6 * _part(i, 0.618)
		var spin := _time * pace * 1.3 + i
		draw_set_transform(place(i, _time, pace), spin * 0.6, Vector2(1.0, 0.35 + 0.65 * absf(sin(spin))) * (0.7 + 0.7 * _part(i, 0.414)))
		draw_colored_polygon(shape(), Color(COLORS[i % COLORS.size()], 0.9))
	draw_set_transform(Vector2.ZERO)


## Miejsce płatka `i` po `time` sekundach; z brzegu ekranu wraca z drugiej strony.
static func place(i: int, time: float, pace: float) -> Vector2:
	var area := VIEW + Vector2.ONE * MARGIN * 2.0
	var start := Vector2(_part(i, 0.755), _part(i, 0.57)) * area
	var drift := start + WIND * pace * time + Vector2(0, sin(time * pace + i) * SWAY)
	return Vector2(fposmod(drift.x, area.x), fposmod(drift.y, area.y)) - Vector2.ONE * MARGIN


static func shape() -> PackedVector2Array:
	return PackedVector2Array([Vector2(-4, 0), Vector2(-2, -2), Vector2(1, -2.4), Vector2(3, -1.2), Vector2(4, 0.4), Vector2(1.6, 2), Vector2(-1.6, 1.8)])


## Równomiernie rozrzucona liczba 0–1 dla numeru `i`.
static func _part(i: int, ratio: float) -> float:
	return fposmod((i + 1) * ratio, 1.0)
