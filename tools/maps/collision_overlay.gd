class_name CollisionOverlay
extends Node2D
## Nakładka podglądu mapy (tools/render_map.gd): czerwone kratki = nie da się wejść,
## niebieskie = przejście na inną mapę, żółte = dziura w brzegu (bohater dojdzie do krawędzi poza przejściem),
## cienka siatka = granice kratek.

const BLOCKED := Color(0.9, 0.1, 0.1, 0.45)
const EXIT := Color(0.15, 0.4, 1.0, 0.5)
const GRID := Color(0, 0, 0, 0.12)
const LEAK := Color(1.0, 0.9, 0.0, 0.8)

var _blocked: Array[Vector2i] = []
var _exits: Array[Vector2i] = []
var _leaks: Array[Vector2i] = []
var _bounds := Rect2i()


## Zbiera kratki z mapy, która jest już w drzewie sceny (blokery muszą mieć gotowe _ready).
func read_map(map: Node) -> void:
	var ground: TileMapLayer = map.get_node("Ground")
	var obstacles: TileMapLayer = map.get_node_or_null("Obstacles")
	_bounds = ground.get_used_rect()
	for y in range(_bounds.position.y, _bounds.end.y):
		for x in range(_bounds.position.x, _bounds.end.x):
			var c := Vector2i(x, y)
			if _is_exit(c):
				_exits.append(c)
			elif not Grid.is_walkable(get_tree(), ground, obstacles, c):
				_blocked.append(c)
	var hero := map.get_node_or_null("Hero") as Node2D
	if hero:
		var walkable := func(c: Vector2i) -> bool: return Grid.is_walkable(get_tree(), ground, obstacles, c) or _is_exit(c)
		_leaks = MapReach.edge_leaks(Grid.to_cell(hero.position), _bounds, walkable, _is_exit)
		print("Dziury w brzegu: ", _leaks if not _leaks.is_empty() else "brak")
	queue_redraw()


func _is_exit(c: Vector2i) -> bool:
	for exit: MapExit in get_tree().get_nodes_in_group("map_exits"):
		if exit.contains(c):
			return true
	return false


func _draw() -> void:
	var size := Vector2.ONE * Grid.TILE_SIZE
	for c in _blocked:
		draw_rect(Rect2(Vector2(c) * Grid.TILE_SIZE, size), BLOCKED)
	for c in _exits:
		draw_rect(Rect2(Vector2(c) * Grid.TILE_SIZE, size), EXIT)
	for c in _leaks:
		draw_rect(Rect2(Vector2(c) * Grid.TILE_SIZE, size), LEAK)
	for x in range(_bounds.position.x, _bounds.end.x + 1):
		draw_line(Vector2(x, _bounds.position.y) * Grid.TILE_SIZE, Vector2(x, _bounds.end.y) * Grid.TILE_SIZE, GRID)
	for y in range(_bounds.position.y, _bounds.end.y + 1):
		draw_line(Vector2(_bounds.position.x, y) * Grid.TILE_SIZE, Vector2(_bounds.end.x, y) * Grid.TILE_SIZE, GRID)
