class_name SeedBridge
extends FloodZone
## Strumień soku w poprzek drogi. Gdy nasiono (`seed_flag`) już w nim leży, a sięga do niego światło kwiatu
## (EmberLamp), wyrasta z niego most na kratkach `bridge`. Bez światła most znowu się zwija.

const BRIDGE := preload("res://assets/objects/labyrinth/seed_bridge.png")  ## droga z góry na dół
const BRIDGE_SIDE := preload("res://assets/objects/labyrinth/seed_bridge_side.png")  ## droga w bok
const SEED := preload("res://assets/objects/labyrinth/seed_afloat.png")
const GROW_TIME := 0.5

@export var seed_flag := ""
@export var bridge := Rect2i()  ## kratki mostu względem kratki węzła

var _grown := false
var _planks: Sprite2D
var _seed: Sprite2D
var _motion: Tween


func _ready() -> void:
	super()
	var layer := Node2D.new()
	layer.name = "Bridge"
	layer.position.y = SURFACE_Y + 1.0  # nad powierzchnią soku, pod postaciami
	var middle := (Vector2(cell + bridge.position) + Vector2(bridge.size) / 2.0) * Grid.TILE_SIZE
	_seed = _add_sprite(layer, SEED, middle)
	_planks = _add_sprite(layer, BRIDGE_SIDE if _goes_sideways() else BRIDGE, middle)
	_planks.region_enabled = true
	get_parent().add_child.call_deferred(layer, true)
	set_process(false)
	_settle.call_deferred()  # kwiat może być na mapie dalej


func is_flooded() -> bool:
	return true


func is_grown() -> bool:
	return _grown


func blocks(c: Vector2i) -> bool:
	return covers(c) and not (_grown and bridge.has_point(c - cell))


## Kratki mostu na mapie.
func span() -> Rect2i:
	return Rect2i(cell + bridge.position, bridge.size)


func _on_flag_set(_flag: String) -> void:
	_refresh()


func _process(_delta: float) -> void:
	_refresh()


func _settle() -> void:
	_grown = _should_grow()
	_seed.visible = Game.has_flag(seed_flag) and not _grown
	_unroll(1.0 if _grown else 0.0)


func _should_grow() -> bool:
	var ground := get_parent().get_node("Ground") as TileMapLayer
	var walls := get_parent().get_node("Obstacles") as TileMapLayer
	return Game.has_flag(seed_flag) and PuzzleMap.light(get_tree(), ground, walls).opens(span())


func _refresh() -> void:
	_seed.visible = Game.has_flag(seed_flag) and not _grown
	var change := _should_grow() != _grown
	var crossing := RootPlate.standing(get_tree()).any(func(c: Vector2i) -> bool: return span().has_point(c))
	set_process(change and _grown and crossing)  # nikt nie wpadnie do soku
	if not change or is_processing():
		return
	_grown = not _grown
	_seed.visible = not _grown
	Sound.play(&"roots")
	var wait := FarView.show_change(self, Rect2(bridge), _grown)
	if _motion:
		_motion.kill()
	_motion = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_motion.tween_method(_unroll, 0.0 if _grown else 1.0, 1.0 if _grown else 0.0, GROW_TIME).set_delay(wait)


## Most rozwija się od środka na oba brzegi; `share` 0–1.
func _unroll(share: float) -> void:
	var axis := Vector2.AXIS_X if _goes_sideways() else Vector2.AXIS_Y
	var part := Rect2(Vector2.ZERO, _planks.texture.get_size())
	var length := roundf(part.size[axis] * share / 2.0) * 2.0
	part.position[axis] = (part.size[axis] - length) / 2.0
	part.size[axis] = length
	_planks.visible = length > 0.0
	_planks.region_rect = part


func _goes_sideways() -> bool:
	return bridge.size.x >= bridge.size.y  # kwadrat 3×3 to most w bok przez cały korytarz


func _add_sprite(layer: Node2D, texture: Texture2D, middle: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.position = (middle - layer.position).round()
	layer.add_child(sprite)
	return sprite
