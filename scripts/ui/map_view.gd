class_name MapView
extends Control
## Obrazek mapy ze znakami: przejścia, cele i bohater. Wspólny dla mapy w rogu i całej mapy.

const PAINT := preload("res://shaders/map_paint.gdshader")
const MIN_SPREAD := 6.0  ## próbkowanie (px świata) przy małym pomniejszeniu
const SPREAD_PER_SCALE := 1.5
const ICON_INSET := 5.0
const HERO_COLOR := UiStyle.COLOR_INK_HIGHLIGHT
const WAY_COLOR := UiStyle.COLOR_TEXT

var _world := Vector2.ZERO
var _hero: Hero
var _exits: Array[Rect2i] = []
var _goals: Array[MapGoal] = []
var _hero_point := Vector2.ZERO
var _marks: Control


func _init(snapshot: MapSnapshot, hero: Hero, box: Vector2) -> void:
	_world = Vector2(snapshot.world_size)
	_hero = hero
	size = MapLayout.fit(_world, box)
	var picture := TextureRect.new()
	picture.texture = snapshot.get_texture()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.size = size
	var paint := ShaderMaterial.new()
	paint.shader = PAINT
	paint.set_shader_parameter("spread", maxf(MIN_SPREAD, _world.x / size.x * SPREAD_PER_SCALE))
	picture.material = paint
	add_child(picture)
	_marks = Control.new()
	_marks.draw.connect(_draw_marks)
	add_child(_marks)


## Które przejścia i cele zaznaczyć.
func show_marks(exits: Array[Rect2i], goals: Array[MapGoal]) -> void:
	_exits = exits
	_goals = goals
	_marks.queue_redraw()


func _process(_delta: float) -> void:
	var cells := Rect2i(Grid.to_cell(_hero.position), Vector2i.ONE)
	var point := MapLayout.point(cells, _world, size, ICON_INSET)
	if point != _hero_point:
		_hero_point = point
		_marks.queue_redraw()


func _draw_marks() -> void:
	var map_size := Vector2i(_world) / Grid.TILE_SIZE
	for cells in _exits:
		if not _goals.any(func(goal: MapGoal) -> bool: return goal.cells == cells):
			var way := MapIcons.way(MapLayout.exit_direction(cells, map_size))
			_draw_icon(way, MapLayout.point(cells, _world, size, ICON_INSET), WAY_COLOR)
	_draw_icon(MapIcons.hero(), _hero_point, HERO_COLOR)
	for goal in _goals:
		var shape := QuestMarkerArt.pixels(goal.marker)
		# Znacznik wisi nad swoim miejscem (jak w świecie), żeby nie zasłaniać bohatera stojącego obok.
		var center := MapLayout.point(goal.cells, _world, size, ICON_INSET)
		center.y = maxf(ICON_INSET, center.y - MapIcons.size_of(shape).y / 2)
		_draw_icon(shape, center, UiStyle.COLOR_HIGHLIGHT)


func _draw_icon(shape: Array[Vector2i], center: Vector2, color: Color) -> void:
	UiStyle.draw_icon(_marks, shape, center - Vector2(MapIcons.size_of(shape) / 2), color)
