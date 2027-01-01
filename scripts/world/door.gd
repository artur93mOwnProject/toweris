class_name Door
extends Sprite2D
## Drzwi narysowane na grafice budynku: grafika ma dwie wersje (drzwi zamknięte i otwarte).
## FloorMap otwiera drzwi, zanim bohater przez nie przejdzie na inną mapę, i zamyka je za bohaterem,
## który z nich właśnie wyszedł. Kratka drzwi = kratka, na której stoi ten węzeł.

const HOLD_TIME := 0.3  ## ile sekund drzwi stoją otwarte, zanim ekran się ściemni albo zamkną się za bohaterem

@export var open_texture: Texture2D
@export var width := 1  ## tyle kratek w prawo zajmuje przejście

var is_open := false
var _closed_texture: Texture2D


func _ready() -> void:
	add_to_group("doors")
	_closed_texture = texture


func cell() -> Vector2i:
	return Grid.to_cell(global_position)


func covers(c: Vector2i) -> bool:
	return Rect2i(cell(), Vector2i(width, 1)).has_point(c)


## Drzwi na kratce `c` albo null.
static func at(tree: SceneTree, c: Vector2i) -> Door:
	for door: Door in tree.get_nodes_in_group("doors"):
		if door.covers(c):
			return door
	return null


func set_open(value: bool) -> void:
	is_open = value
	texture = open_texture if value else _closed_texture


## Otwiera drzwi i chwilę czeka (bohater wchodzi do środka).
func open() -> void:
	set_open(true)
	await get_tree().create_timer(HOLD_TIME).timeout


## Bohater właśnie wyszedł: drzwi są otwarte, po chwili się zamykają.
func close_behind() -> void:
	set_open(true)
	await get_tree().create_timer(HOLD_TIME).timeout
	set_open(false)
