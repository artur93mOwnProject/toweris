class_name PairPuzzle
extends RefCounted
## Zagadka dla dwojga odczytana z gotowej mapy labiryntu i wszystkie stany, do których gracz może ją doprowadzić.
## Stan: [kratka bohatera, płyta pod nim, płyta towarzysza, kratka towarzysza, przestawione rzeczy (maska bitów)].
## Kratka bohatera = pierwsza kratka obszaru, po którym da się teraz chodzić (towarzysz przy nim ma tę samą); płyta -1 = na żadnej (towarzysz idzie za bohaterem).

const STEPS: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const NOBODY := -1

var start := Vector2i.ZERO
var goal := Vector2i.ZERO  ## kratka wyjścia dalej
var goal_needs_pair := false
var things := {}  ## nazwa -> kratka, przy której trzeba stanąć
var plates: Array[Dictionary] = []

var _floor := {}
var _open := {}
var _gates: Array[Dictionary] = []
var _floods: Array[Dictionary] = []
var _rivers: Array[Dictionary] = []
var _actions: Array[Dictionary] = []  # {spots, flag, kind}
var _bits := {}  # flaga -> bit
var _areas := {}


func _init(scene: String, forward_exit: String) -> void:
	var map: Node = (load(scene) as PackedScene).instantiate()
	var walls: TileMapLayer = map.get_node("Obstacles")
	for c in (map.get_node("Ground") as TileMapLayer).get_used_cells():
		if walls.get_cell_source_id(c) == -1:
			_open[c] = true
	_floor = _open.duplicate()
	for child in map.get_children():
		if child is Node2D and not child is TileMapLayer:
			_read(child, map)
	var exit := map.get_node(forward_exit) as MapExit
	goal = Grid.to_cell(exit.position) + exit.area.size / 2
	goal_needs_pair = exit is PairExit
	map.free()
	assert(_bits.size() < 30)


func _read(child: Node2D, map: Node) -> void:
	var cell := Grid.to_cell(child.position)
	if child is MapObject:
		child.cell = cell
	if child is Hero:
		start = cell
	elif child is Marker2D:  # miejsce strażnika: po wygranej walce puszczają korzenie za nim
		_act(child.name, "once", _around(cell), "root_guardian_beaten", true)
	elif child is PlateGate:
		_gates.append({"area": _area_of(child), "circuit": child.circuit, "all": child.needs_all, "flag": _bit(child.calm_flag)})
	elif child is RootGate:
		_gates.append({"area": _area_of(child), "circuit": "", "all": false, "flag": _bit(child.calm_flag)})
	elif child is SeedBridge:
		_rivers.append({"area": _area_of(child), "bridge": child.span(), "seed": _bit(child.seed_flag)})
	elif child is FloodZone:
		_floods.append({"area": _area_of(child), "flag": _bit(child.lever_flag), "when_set": child.flooded_when_set})
	elif child is RootPlate:
		plates.append({"cell": cell, "circuit": child.circuit, "name": String(child.name)})
	elif child is Crevice:
		var lever := map.get_node(child.lever_name) as SwitchObject
		_act(child.name, "swing" if not lever is OneWaySwitch else "pair", [cell + Vector2i.DOWN] as Array[Vector2i], lever.flag, true)
	elif child is SeedPod:
		var bank: Array[Vector2i] = []
		for reach: Vector2i in child.reach_cells:  # celuje się, stojąc obok tych kratek
			bank.append_array(_around(cell + reach))
		_act(child.name, "pair", bank, child.seed_flag, true)
	elif child is EmberLamp:
		_act(child.name, "lamp", _around(cell), child.lit_flag, false, cell)
	elif child is OneWaySwitch:
		_act(child.name, "once", _around(cell), child.flag, false)
	if child is MapObject and not child is Partner and not (child is RootGate or child is FloodZone):
		if child is Interactable and not (child is RootPlate or child is SeedPod):
			things[String(child.name)] = cell
		for c: Vector2i in child.covered_cells():
			if child.blocks(c):
				_floor.erase(c)


## Wszystkie osiągalne stany -> stany po jednym ruchu. `with_partner` = false: bohater jest sam.
func explore(with_partner := true) -> Dictionary:
	var graph := {}
	var queue: Array[Array] = [_state(start, NOBODY, NOBODY, start, 0)]
	while not queue.is_empty():
		var state: Array = queue.pop_back()
		if graph.has(state):
			continue
		graph[state] = _moves(state, with_partner)
		queue.append_array(graph[state])
		queue.append(_state(start, NOBODY, NOBODY, start, state[4]))  # wycofał się z mapy albo wczytał grę: wracają we dwóch
	return graph


## Stany, w których obaj stoją przy wyjściu.
func won(state: Array) -> bool:
	return state[1] == NOBODY and together(state) and is_near(state, goal)


func together(state: Array) -> bool:
	return state[2] == NOBODY and state[0] == state[3]


func is_near(state: Array, target: Vector2i) -> bool:
	var area := _areas_for(state)
	return area.get(target) == state[0] or STEPS.any(func(step: Vector2i) -> bool: return area.get(target + step) == state[0])


## Stany, z których nie da się już dojść do żadnego ze stanów spełniających `target`.
func stuck(graph: Dictionary, target: Callable) -> Array:
	var back := {}
	var queue: Array[Array] = []
	var good := {}
	for state: Array in graph:
		for next: Array in graph[state]:
			if not back.has(next):
				back[next] = []
			back[next].append(state)
		if target.call(state):
			good[state] = true
			queue.append(state)
	while not queue.is_empty():
		for state: Array in back.get(queue.pop_back(), []):
			if not good.has(state):
				good[state] = true
				queue.append(state)
	return graph.keys().filter(func(state: Array) -> bool: return not good.has(state))


## Najkrótsza droga do wyjścia, stan po stanie; pusta = nie da się.
func shortest_win() -> Array[Array]:
	var first := _state(start, NOBODY, NOBODY, start, 0)
	var seen := {first: []}
	var queue: Array[Array] = [first]
	var head := 0
	while head < queue.size():
		var state := queue[head]
		head += 1
		if won(state):
			var way: Array[Array] = [state]
			while way[0] != first:
				way.push_front(seen[way[0]])
			return way
		for next: Array in _moves(state, true):
			if not seen.has(next):
				seen[next] = state
				queue.append(next)
	return []


## Kratki do przestawiania, które wypadły w ścianie albo poza zasięgiem kogokolwiek.
func misplaced() -> Array[String]:
	var bad: Array[String] = []
	for plate in plates:
		if not _floor.has(plate.cell):
			bad.append(plate.name)
	for action in _actions:
		if not action.spots.any(func(c: Vector2i) -> bool: return _floor.has(c)):
			bad.append(action.name)
	return bad


## Ruchy ze stanu. Obszary łączą się i dzielą, więc po każdym ruchu wiadomo dokładnie, gdzie bohater stanął;
## gdy może stać gdziekolwiek (woła towarzysza), sprawdzamy każdą część obszaru.
func _moves(state: Array, with_partner: bool) -> Array[Array]:
	var result: Array[Array] = []
	var hero: Vector2i = state[0]
	var under: int = state[1]
	var post: int = state[2]
	var friend: Vector2i = state[3]
	var mask: int = state[4]
	var with_hero := together(state)
	var area := _areas_for(state)
	if under != NOBODY:  # żeby zrobić coś innego, musi najpierw zejść z płyty
		var here: Vector2i = plates[under].cell
		result.append(_state(here, NOBODY, post, here if with_hero else friend, mask))
	for i in plates.size():
		var here: Vector2i = plates[i].cell
		if under == NOBODY and area.get(here) == hero:
			var comes := with_hero or post == i
			result.append(_state(here, i, NOBODY if comes else post, here if comes else friend, mask))
		if with_partner and under == NOBODY and post != i and _friend_can_reach(state, here):  # wskazuje się, stojąc obok płyty
			for spot in _around(here):
				if area.get(spot) == hero:
					result.append(_state(spot, NOBODY, i, here, mask))
	if with_partner and post != NOBODY:
		var left := _areas_with(mask, _pressed(under, NOBODY))
		if left.get(friend) == left.get(hero) or under == NOBODY and _parts(area, hero, left).has(left.get(friend)):
			var spot: Vector2i = plates[under].cell if under != NOBODY else left.get(friend)
			if left.get(spot) == left.get(friend):
				result.append(_state(spot, under, NOBODY, spot, mask))
				if under != NOBODY:  # bohater zszedł z płyty, zanim towarzysz przeszedł
					result.append(_state(spot, NOBODY, NOBODY, friend, mask))
	for action in _actions if under == NOBODY else [] as Array[Dictionary]:
		if action.pair and not (with_partner and with_hero) or not _is_allowed(action, mask):
			continue
		for spot: Vector2i in action.spots:
			if area.get(spot) == hero:
				result.append(_state(spot, NOBODY, post, spot if with_hero else friend, mask ^ action.bit))
	return result


func _is_allowed(action: Dictionary, mask: int) -> bool:
	var is_on := bool(mask & action.bit)
	match action.kind:
		"lamp":
			return RootLight.can_toggle(is_on, _lit_count(mask)) and not _is_wet(action.at, mask)
		"swing":
			return true
	return not is_on


## Obszary po zmianie, na które rozpada się obszar `hero`.
func _parts(area: Dictionary, hero: Vector2i, after: Dictionary) -> Dictionary:
	var parts := {}
	for c: Vector2i in area:
		if area[c] == hero and after.has(c):
			parts[after[c]] = true
	return parts


## Towarzysz schodzi ze swojej płyty, zanim ruszy, więc liczą się tylko zapory, które otworzy ktoś inny.
func _friend_can_reach(state: Array, target: Vector2i) -> bool:
	var area := _areas_with(state[4], _pressed(state[1], NOBODY))
	return area.has(target) and area.get(state[3]) == area.get(target)


## `hero` i `friend` to kratki, na których naprawdę stoją; do stanu trafia obszar bohatera, a towarzysz przy nim ma ten sam.
func _state(hero: Vector2i, under: int, post: int, friend: Vector2i, mask: int) -> Array:
	var pressed := _pressed(under, post)
	for gate in _gates:  # zapora dla dwojga zatrzaskuje się otwarta
		if gate.all and PlateCircuit.is_open(_cells_of(gate.circuit), pressed, true):
			mask |= gate.flag
	var area := _areas_with(mask, pressed)
	var here: Vector2i = area.get(hero, hero)
	return [here, under, post, here if post == NOBODY and area.get(friend) == here else friend, mask]


func _areas_for(state: Array) -> Dictionary:
	return _areas_with(state[4], _pressed(state[1], state[2]))


func _pressed(under: int, post: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for i: int in [under, post]:
		if i != NOBODY:
			cells.append(plates[i].cell)
	cells.sort()
	return cells


## Kratka -> pierwsza kratka jej obszaru.
func _areas_with(mask: int, pressed: Array[Vector2i]) -> Dictionary:
	var key := [mask, pressed]
	if _areas.has(key):
		return _areas[key]
	var closed := {}
	for gate in _gates:
		if not (gate.flag and mask & gate.flag) and not (not gate.all and PlateCircuit.is_open(_cells_of(gate.circuit), pressed, false)):
			_mark(closed, gate.area)
	for flood in _floods:
		if _is_flooded(flood, mask):
			_mark(closed, flood.area)
	var light := _light(mask)
	for river in _rivers:
		var dry := {}
		if mask & river.seed and light.opens(river.bridge):
			_mark(dry, river.bridge)
		var wet := {}
		_mark(wet, river.area)
		for c: Vector2i in wet:
			if not dry.has(c):
				closed[c] = true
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
	_areas[key] = area
	return area


func _light(mask: int) -> LightField:
	var lamps: Array[Vector2i] = []
	for action in _actions:
		if action.kind == "lamp" and mask & action.bit:
			lamps.append(action.at)
	return LightField.new(lamps, {}, {}, func(c: Vector2i) -> bool: return not _open.has(c))


func _lit_count(mask: int) -> int:
	return _actions.filter(func(a: Dictionary) -> bool: return a.kind == "lamp" and bool(mask & a.bit)).size()


func _is_wet(cell: Vector2i, mask: int) -> bool:
	return _floods.any(func(flood: Dictionary) -> bool: return flood.area.has_point(cell) and _is_flooded(flood, mask))


func _is_flooded(flood: Dictionary, mask: int) -> bool:
	return bool(mask & flood.flag) == flood.when_set


func _cells_of(circuit: String) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for plate in plates:
		if plate.circuit == circuit and not circuit.is_empty():
			cells.append(plate.cell)
	return cells


func _act(node_name: String, kind: String, spots: Array[Vector2i], flag: String, pair: bool, at := Vector2i.ZERO) -> void:
	_actions.append({"name": node_name, "kind": kind, "spots": spots, "bit": _bit(flag), "pair": pair, "at": at})


func _bit(flag: String) -> int:
	if flag.is_empty():
		return 0
	if not _bits.has(flag):
		_bits[flag] = 1 << _bits.size()
	return _bits[flag]


static func _around(cell: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for step in STEPS:
		cells.append(cell + step)
	return cells


static func _area_of(object: MapObject) -> Rect2i:
	return Rect2i(object.cell + object.footprint.position, object.footprint.size)


static func _mark(cells: Dictionary, area: Rect2i) -> void:
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			cells[Vector2i(x, y)] = true
