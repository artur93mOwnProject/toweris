class_name MapView
extends Control
## Pomniejszony obrazek mapy ze znakami: przejścia, bohater i cele.

const PAINT := preload("res://data/materials/map_paint.tres")
const MIN_SPREAD := 6.0  ## próbkowanie (px świata) przy małym pomniejszeniu
const SPREAD_PER_SCALE := 1.5
const ICON_SCALE := 2  ## powiększenie znaków (całe piksele), żeby nie trzeba było ich szukać
const ICON_INSET := 5.0 * ICON_SCALE
const HERO_COLOR := UiStyle.COLOR_INK_HIGHLIGHT
const WAY_COLOR := UiStyle.COLOR_TEXT

var _world := Vector2.ZERO
var _hero_cell := Vector2i.ZERO
var _exits: Array[Rect2i] = []
var _goals: Array[MapGoal] = []
var _marks: Control


func _init(snapshot: MapSnapshot, hero_cell: Vector2i, exits: Array[Rect2i], goals: Array[MapGoal],
		box: Vector2, cover: Texture2D = null) -> void:
	_world = Vector2(snapshot.world_size)
	_hero_cell = hero_cell
	_exits = exits
	_goals = goals
	size = MapLayout.fit(_world, box)
	var picture := TextureRect.new()
	picture.texture = snapshot.get_texture()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.size = size
	var paint: ShaderMaterial = PAINT.duplicate()  # `spread` zależy od rozmiaru tej mapy
	paint.set_shader_parameter("spread", maxf(MIN_SPREAD, _world.x / size.x * SPREAD_PER_SCALE))
	picture.material = paint
	add_child(picture)
	if cover:  # chmury nad nieodkrytymi krainami mapy świata
		var clouds := TextureRect.new()
		clouds.texture = cover
		clouds.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		clouds.size = size
		add_child(clouds)
	_marks = Control.new()
	_marks.draw.connect(_draw_marks)
	add_child(_marks)


func _draw_marks() -> void:
	var map_size := Vector2i(_world) / Grid.TILE_SIZE
	for cells in _exits:
		if not _goals.any(func(goal: MapGoal) -> bool: return goal.cells == cells):
			_draw_icon(MapIcons.way(MapLayout.exit_direction(cells, map_size)), _point(cells), WAY_COLOR)
	_draw_icon(MapIcons.hero(), _point(Rect2i(_hero_cell, Vector2i.ONE)), HERO_COLOR)
	for goal in _goals:
		var shape := QuestMarkerArt.pixels(goal.marker)
		# Znacznik wisi nad swoim miejscem (jak w świecie), żeby nie zasłaniać bohatera stojącego obok.
		var center := _point(goal.cells)
		center.y = maxf(ICON_INSET, center.y - MapIcons.size_of(shape).y / 2 * ICON_SCALE)
		_draw_icon(shape, center, UiStyle.COLOR_HIGHLIGHT)


func _draw_icon(shape: Array[Vector2i], center: Vector2, color: Color) -> void:
	_marks.draw_set_transform(center, 0.0, Vector2.ONE * ICON_SCALE)
	UiStyle.draw_icon(_marks, shape, -Vector2(MapIcons.size_of(shape) / 2), color)


func _point(cells: Rect2i) -> Vector2:
	return MapLayout.point(cells, _world, size, ICON_INSET)
