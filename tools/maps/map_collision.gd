class_name MapCollision
extends RefCounted
## Kolizje mapy odczytane prosto ze sceny, bez uruchamiania gry (testy, podgląd mapy):
## podłoże (Ground), warstwa przeszkód (Obstacles), obiekty (MapObject) i przejścia (MapExit).
## Pilnuje zasad map: brzeg jest szczelny (z mapy wychodzi się tylko przejściami)
## i do każdego przejścia da się dojść ze startu bohatera.

var bounds := Rect2i()
var hero_cell := Vector2i.ZERO
var has_hero := false

var _ground: TileMapLayer
var _obstacles: TileMapLayer
var _objects: Array[MapObject] = []
var _barriers: Array[MapObject] = []  # korzenie i woda z zagadek: gracz je otwiera (test_hollow_puzzle.gd); bez nazw typów, bo narzędzia nie mają autoloadów gry
var _exits: Array[MapExit] = []


func _init(map: Node) -> void:
	_ground = map.get_node_or_null("Ground")
	_obstacles = map.get_node_or_null("Obstacles")
	if _ground:
		bounds = _ground.get_used_rect()
	for child in map.get_children():
		if child is MapExit:
			child.cell = Grid.to_cell(child.position)  # jak w _ready, ale bez drzewa sceny
			_exits.append(child)
		elif child is MapObject:
			child.cell = Grid.to_cell(child.position)
			(_barriers if "calm_flag" in child or "flooded_when_set" in child else _objects).append(child)
		elif child is Hero:
			hero_cell = Grid.to_cell(child.position)
			has_hero = true


func is_exit(c: Vector2i) -> bool:
	return _exits.any(func(e: MapExit) -> bool: return e.contains(c))


## Czy bohater może stanąć na kratce (przejście liczy się jako otwarte, nawet gdy jest zamknięte,
## ale ściana z kafelków albo obiekt blokują je tak samo jak w grze).
func is_walkable(c: Vector2i) -> bool:
	return is_passable(c) and not _barriers.any(func(o: MapObject) -> bool: return o.blocks(c))


## To samo, gdy wszystkie zagadki na mapie są rozwiązane.
func is_passable(c: Vector2i) -> bool:
	if _ground == null or _ground.get_cell_source_id(c) == -1:
		return false
	if _obstacles and _obstacles.get_cell_source_id(c) != -1:
		return false
	return not _objects.any(func(o: MapObject) -> bool: return o.blocks(c))


## Kratki krawędzi mapy, do których bohater dojdzie poza przejściem (powinno być pusto).
func leaks() -> Array[Vector2i]:
	return MapReach.edge_leaks(hero_cell, bounds, is_passable, is_exit)


## Nazwy przejść, do których nie da się dojść ze startu bohatera (powinno być pusto).
func unreachable_exits() -> Array[String]:
	var reach := MapReach.reachable(hero_cell, bounds.grow(1), is_passable)
	var names: Array[String] = []
	for exit in _exits:
		var reached := false
		for y in range(exit.area.position.y, exit.area.end.y):
			for x in range(exit.area.position.x, exit.area.end.x):
				reached = reached or reach.has(exit.cell + Vector2i(x, y))
		if not reached:
			names.append(exit.name)
	return names
