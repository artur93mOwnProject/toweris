class_name RootGate
extends Interactable
## Żywe korzenie w poprzek przejścia: blokują drogę, dopóki nie sięgnie do nich światło latarni (EmberLamp).
## Kępa stoi na każdej kratce `footprint`; przy zmianie kolejno chowają się w ziemię albo z niej wyrastają.

const CLUMPS: Array[Texture2D] = [
	preload("res://assets/objects/hollow/roots_1.png"), preload("res://assets/objects/hollow/roots_2.png"),
]
const FOOT := 7  ## piksele od środka kratki do podstawy kępy
const MOVE_TIME := 0.35
const STAGGER := 0.06  ## opóźnienie kolejnej kępy

## Po tej fladze korzenie odpuszczają na stałe (np. pokonany Stary Odyniec); pusta = nigdy.
@export var calm_flag := ""

var _open := false
var _clumps: Array[Sprite2D] = []
var _motion: Tween


func _ready() -> void:
	super()
	for c in covered_cells():
		_clumps.append(_make_clump(c - cell))
	_settle.call_deferred()  # latarnie mogą być na mapie dalej niż korzenie


## Otwarte przejście nie blokuje i nie ma o czym mówić.
func blocks(c: Vector2i) -> bool:
	return not _open and super(c)


func is_open() -> bool:
	return _open


func _settle() -> void:
	_open = _should_open()
	for i in _clumps.size():
		_rise(1.0 if not _open else 0.0, i)


func _is_calm() -> bool:
	return not calm_flag.is_empty() and Game.has_flag(calm_flag)


func _should_open() -> bool:
	if _is_calm():
		return true
	var ground := get_parent().get_node("Ground") as TileMapLayer
	var walls := get_parent().get_node("Obstacles") as TileMapLayer
	return PuzzleMap.light(get_tree(), ground, walls).opens(Rect2i(cell + footprint.position, footprint.size))


func _on_flag_set(flag: String) -> void:
	super(flag)
	if _should_open() == _open:
		return
	_open = not _open
	Sound.play(&"roots")
	var wait := FarView.show_change(self, Rect2(footprint), _open and not _is_calm())
	if _motion:
		_motion.kill()
	_motion = create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	for i in _clumps.size():
		_motion.tween_method(_rise.bind(i), 0.0 if not _open else 1.0, 1.0 if not _open else 0.0, MOVE_TIME).set_delay(wait + i * STAGGER)


func _make_clump(offset: Vector2i) -> Sprite2D:
	var clump := Sprite2D.new()
	clump.texture = CLUMPS[absi(offset.x + offset.y) % CLUMPS.size()]
	clump.centered = false
	clump.region_enabled = true
	clump.flip_h = absi(offset.x * 3 + offset.y) % 4 >= 2
	clump.position = Vector2(offset * Grid.TILE_SIZE)
	add_child(clump)
	return clump


## Kępa wystaje z ziemi w części `share` (0–1): widać górne wiersze, a podstawa stoi w miejscu.
func _rise(share: float, index: int) -> void:
	var clump := _clumps[index]
	var size := clump.texture.get_size()
	var height := roundf(size.y * share)
	clump.visible = height > 0.0
	clump.region_rect = Rect2(0, 0, size.x, height)
	clump.offset = Vector2(-roundf(size.x / 2.0), FOOT - height)
