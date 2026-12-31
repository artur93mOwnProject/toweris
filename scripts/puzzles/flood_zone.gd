class_name FloodZone
extends MapObject
## Korytarz, który zastawka zalewa albo osusza. Zalany nie przepuszcza bohatera, ale światło leci nad wodą.
## Kształt wody i mokre dno maluje tools/art/paint_caves.py: obrazy całej mapy, z których strefa bierze swój kawałek.

const SURFACE_Y := 1.0
const FADE_TIME := 0.6
const SPILL := 16.0  ## woda sięga poza kratki, aż do ścian (piksele)

@export var lever_flag := ""
@export var mask: Texture2D  ## maska wody dla shadera living_water
@export var bed: Texture2D  ## dno widoczne po osuszeniu
@export var look: Material = preload("res://data/materials/cave_water.tres")  ## woda albo sok drzewa
@export var flooded_when_set := false  ## true = zalewa dopiero przestawiona zastawka

var _water: Sprite2D
var _was_flooded := false


func _ready() -> void:
	super()
	add_to_group(PuzzleMap.FLOODS)
	var surface := Node2D.new()  # mapa sortuje rzeczy wg Y: woda leży tuż nad obrazem podłogi, pod bohaterem i rzeczami
	surface.position.y = SURFACE_Y
	surface.add_child(_make_layer(bed, null))
	_water = _make_layer(mask, look)
	surface.add_child(_water)
	get_parent().add_child.call_deferred(surface)
	_was_flooded = is_flooded()
	_water.modulate.a = float(_was_flooded)
	_water.visible = _was_flooded
	Game.flag_set.connect(_on_flag_set)


func is_flooded() -> bool:
	return Game.has_flag(lever_flag) == flooded_when_set


func covers(c: Vector2i) -> bool:
	return super.blocks(c)


func blocks(c: Vector2i) -> bool:
	return is_flooded() and covers(c)


func _on_flag_set(_flag: String) -> void:
	if is_flooded() == _was_flooded:
		return
	_was_flooded = not _was_flooded
	_water.show()
	var wait := FarView.show_change(self, Rect2(footprint), not _was_flooded)
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_water, "modulate:a", float(_was_flooded), FADE_TIME).set_delay(wait)
	tween.tween_callback(func() -> void: _water.visible = _was_flooded)


func _make_layer(texture: Texture2D, paint: Material) -> Sprite2D:
	var layer := Sprite2D.new()
	var area := Rect2(Rect2i(cell + footprint.position, footprint.size))
	layer.texture = texture
	layer.material = paint
	layer.centered = false
	layer.region_enabled = true
	layer.region_rect = Rect2(area.position * Grid.TILE_SIZE, area.size * Grid.TILE_SIZE).grow(SPILL)
	layer.position = layer.region_rect.position - Vector2(0, SURFACE_Y)
	return layer
