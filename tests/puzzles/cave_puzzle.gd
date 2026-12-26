class_name CavePuzzle
extends RefCounted
## Zagadka odczytana z gotowej mapy sztolni i wszystkie stany, do których gracz może ją doprowadzić.
## Stan = obszar, w którym stoi bohater, oraz przestawione rzeczy (latarnie, lustra, zastawki) jako maska bitów.

const STEPS: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

var start := Vector2i.ZERO
var lamps: Array[Vector2i] = []
var gates: Array[Rect2i] = []
var channels: Array[Rect2i] = []
var things := {}  ## nazwa węzła -> kratka (potwory, przejścia, rzeczy do obejrzenia)
var off_floor: Array[String] = []  ## rzeczy do przestawiania, które wypadły w ścianie

var _floor := {}  # kratki, po których da się chodzić, gdy nie ma korzeni ani wody
var _open := {}  # kratki bez ściany (leci nad nimi światło)
var _switches: Array[Dictionary] = []  # latarnie na początku, potem lustra i zastawki
var _floods: Array[Dictionary] = []
var _bits := {}  # flaga -> numer w masce
var _areas := {}  # maska -> {kratka: pierwsza kratka obszaru}


func _init(scene: String) -> void:
	var map: Node = (load(scene) as PackedScene).instantiate()
	var ground: TileMapLayer = map.get_node("Ground")
	var walls: TileMapLayer = map.get_node("Obstacles")
	for c in ground.get_used_cells():
		if walls.get_cell_source_id(c) == -1:
			_open[c] = true
	_floor = _open.duplicate()
	var levers: Array[Dictionary] = []
	for child in map.get_children():
		if not child is Node2D or child is TileMapLayer:
			continue
		var cell := Grid.to_cell(child.position)
		if child is RootGate:
			gates.append(Rect2i(cell + child.footprint.position, child.footprint.size))
			continue
		if child is FloodZone:
			var area := Rect2i(cell + child.footprint.position, child.footprint.size)
			channels.append(area)
			_floods.append({"area": area, "flag": child.lever_flag, "when_set": child.flooded_when_set})
			continue
		if child is Hero:
			start = cell
			continue
		if child is EmberLamp:
			lamps.append(cell)
			_switches.append({"cell": cell, "flag": child.lit_flag, "beam": child.beam, "kind": "lamp"})
		elif child is AmberMirror:
			levers.append({"cell": cell, "flag": child.flag, "slash": child.starts_slash, "kind": "mirror"})
		elif child is SwitchObject:
			levers.append({"cell": cell, "flag": child.flag, "kind": "lever"})
		if child is MapObject or child is MapExit or child is Monster:
			things[String(child.name)] = cell
		if (child is EmberLamp or child is SwitchObject) and not _open.has(cell):
			off_floor.append(String(child.name))
		if child is MapObject and (not child is Interactable or child.appear_flag.is_empty()):
			child.cell = cell
			for c: Vector2i in child.covered_cells():
				if not child.openings.has(c - cell):
					_floor.erase(c)
	map.free()
	_switches.append_array(levers)
	for i in _switches.size():
		_bits[_switches[i].flag] = i


func switch_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for item in _switches:
		cells.append(item.cell)
	return cells


## Osiągalne stany: stan -> lista stanów, do których prowadzi jeden ruch.
func explore(may_take_back := true) -> Dictionary:
	var graph := {}
	var queue: Array[Vector3i] = [state_at(start, 0)]
	while not queue.is_empty():
		var state: Vector3i = queue.pop_back()
		if graph.has(state):
			continue
		graph[state] = _moves(state, may_take_back)
		queue.append_array(graph[state])
	return graph


func state_at(cell: Vector2i, mask: int) -> Vector3i:
	var spot: Vector2i = areas(mask)[cell]
	return Vector3i(spot.x, spot.y, mask)


## Czy w którymś ze stanów bohater staje na `target` albo tuż obok.
func reaches(states: Array, target: Vector2i) -> bool:
	return states.any(func(state: Vector3i) -> bool: return is_near(state, target))


func is_near(state: Vector3i, target: Vector2i) -> bool:
	var area := areas(state.z)
	var spot := Vector2i(state.x, state.y)
	return area.get(target) == spot or STEPS.any(func(step: Vector2i) -> bool: return area.get(target + step) == spot)


## Najmniej ruchów, po których bohater stoi przy `target`; -1 = nie da się.
func moves_to(target: Vector2i) -> int:
	var seen := {state_at(start, 0): 0}
	var queue: Array[Vector3i] = [state_at(start, 0)]
	while not queue.is_empty():
		var state: Vector3i = queue.pop_front()
		if is_near(state, target):
			return seen[state]
		for next: Vector3i in _moves(state, true):
			if not seen.has(next):
				seen[next] = seen[state] + 1
				queue.append(next)
	return -1


## Stany, z których nie da się wrócić na początek (powinno ich nie być).
func dead_ends(graph: Dictionary) -> Array:
	var back := {}
	for state: Vector3i in graph:
		for next: Vector3i in graph[state]:
			if not back.has(next):
				back[next] = []
			back[next].append(state)
	var first := state_at(start, 0)
	var good := {first: true}
	var queue: Array[Vector3i] = [first]
	while not queue.is_empty():
		for state: Vector3i in back.get(queue.pop_back(), []):
			if not good.has(state):
				good[state] = true
				queue.append(state)
	return graph.keys().filter(func(state: Vector3i) -> bool: return not good.has(state))


## Kratka -> pierwsza kratka jej obszaru, gdy rzeczy z `mask` są przestawione.
func areas(mask: int) -> Dictionary:
	if _areas.has(mask):
		return _areas[mask]
	var closed := {}
	var light := _light(mask)
	for gate in gates:
		if not light.opens(gate):
			_mark(closed, gate)
	for flood in _floods:
		if _is_flooded(flood, mask):
			_mark(closed, flood.area)
	var area := {}
	for first: Vector2i in _floor:
		if area.has(first) or closed.has(first):
			continue
		area[first] = first
		var queue: Array[Vector2i] = [first]
		while not queue.is_empty():
			var c: Vector2i = queue.pop_back()
			for step in STEPS:
				if _floor.has(c + step) and not area.has(c + step) and not closed.has(c + step):
					area[c + step] = first
					queue.append(c + step)
	_areas[mask] = area
	return area


func _moves(state: Vector3i, may_take_back: bool) -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	for i in _switches.size():
		var item := _switches[i]
		var is_on := bool(state.z & (1 << i))
		if item.kind == "lamp":
			if not RootLight.can_toggle(is_on, _lit_count(state.z)) or (is_on and not may_take_back) or _is_wet(item.cell, state.z):
				continue
		for step in STEPS:
			var spot: Vector2i = item.cell + step
			if areas(state.z).get(spot) == Vector2i(state.x, state.y):
				var next := state_at(spot, _drown(state.z ^ (1 << i)))
				if not result.has(next):
					result.append(next)
	return result


## Woda gasi latarnie, które zalała.
func _drown(mask: int) -> int:
	for i in _switches.size():
		if _switches[i].kind == "lamp" and _is_wet(_switches[i].cell, mask):
			mask &= ~(1 << i)
	return mask


func _light(mask: int) -> LightField:
	var plain: Array[Vector2i] = []
	var sources := {}
	var mirrors := {}
	for i in _switches.size():
		var item := _switches[i]
		var is_on := bool(mask & (1 << i))
		if item.kind == "mirror":
			mirrors[item.cell] = item.slash != is_on
		elif item.kind == "lamp" and is_on:
			if item.beam == Vector2i.ZERO:
				plain.append(item.cell)
			else:
				sources[item.cell] = item.beam
	return LightField.new(plain, sources, mirrors, func(c: Vector2i) -> bool: return not _open.has(c))


func _lit_count(mask: int) -> int:
	var total := 0
	for i in _switches.size():
		total += int(_switches[i].kind == "lamp" and bool(mask & (1 << i)))
	return total


func _is_flooded(flood: Dictionary, mask: int) -> bool:
	return bool(mask & (1 << _bits[flood.flag])) == flood.when_set


func _is_wet(cell: Vector2i, mask: int) -> bool:
	return _floods.any(func(flood: Dictionary) -> bool: return flood.area.has_point(cell) and _is_flooded(flood, mask))


static func _mark(cells: Dictionary, area: Rect2i) -> void:
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			cells[Vector2i(x, y)] = true
