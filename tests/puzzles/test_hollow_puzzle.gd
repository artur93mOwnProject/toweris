extends TestCase
## Zagadka na prawdziwej mapie sztolni: da się ją rozwiązać z każdego stanu, a do odyńca nie wystarczy
## samo zapalanie latarni. Przeszukuje wszystkie stany (obszar, w którym stoi bohater + zapalone latarnie).

const HOLLOW := "res://scenes/world/hollow.tscn"
const STEPS: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

var _floor := {}  # kratki, po których da się chodzić, gdy wszystkie korzenie są schowane
var _lamps: Array[Vector2i] = []
var _lamps_on_floor := true
var _gates: Array[Rect2i] = []
var _veins: Array[Vector2i] = []
var _start := Vector2i.ZERO
var _boar := Vector2i.ZERO
var _areas := {}  # zapalone latarnie (maska) -> {kratka: numer obszaru}


func before_each() -> void:
	if not _floor.is_empty():
		return
	var map: Node = (load(HOLLOW) as PackedScene).instantiate()
	var ground: TileMapLayer = map.get_node("Ground")
	var walls: TileMapLayer = map.get_node("Obstacles")
	for c in ground.get_used_cells():
		if walls.get_cell_source_id(c) == -1:
			_floor[c] = true
	for child in map.get_children():
		var cell := Grid.to_cell(child.position) if child is Node2D else Vector2i.ZERO
		if child is RootGate:
			_gates.append(Rect2i(cell + child.footprint.position, child.footprint.size))
			continue
		if child is EmberLamp:
			_lamps.append(cell)
			_lamps_on_floor = _lamps_on_floor and _floor.has(cell)
		elif child.name == "Hero":
			_start = cell
		elif child.name == "OldBoar":
			_boar = cell
		elif child is Interactable and child.done_flag.begins_with("amber_vein"):
			_veins.append(cell)
		if child is MapObject:
			child.cell = cell
			for c: Vector2i in child.covered_cells():
				_floor.erase(c)
	map.free()


func test_map_has_the_puzzle() -> void:
	assert_eq(_lamps.size(), 6)
	assert_true(_lamps_on_floor, "latarnie nie stoją w ścianie")
	assert_eq(_gates.size(), 6)
	assert_eq(_veins.size(), 3)


func test_every_gate_really_closes_the_way() -> void:
	var all_closed := _areas_for(0)
	for gate in _gates:
		var sides := {}
		for y in range(gate.position.y - 1, gate.end.y + 1):
			for x in range(gate.position.x - 1, gate.end.x + 1):
				if all_closed.has(Vector2i(x, y)):
					sides[all_closed[Vector2i(x, y)]] = true
		assert_eq(sides.size(), 2, "korzenie %s dzielą na dwie strony" % gate)


func test_roots_never_grow_next_to_a_lamp() -> void:
	for lamp in _lamps:
		for step in STEPS:
			assert_false(_gates.any(func(g: Rect2i) -> bool: return g.has_point(lamp + step)), str(lamp))


func test_boar_and_all_amber_can_be_reached() -> void:
	var states := _explore(true)
	assert_true(_reaches(states, _boar), "odyniec")
	for vein in _veins:
		assert_true(_reaches(states, vein), "żyła %s" % vein)


func test_boar_needs_a_spark_carried_back() -> void:
	assert_false(_reaches(_explore(false), _boar), "bez zabierania iskier nie da się dojść")


func test_hero_can_never_get_stuck() -> void:
	var forward := _explore(true)
	for state: Vector3i in forward:
		for next: Vector3i in _moves(state, true):
			assert_true(_moves(next, true).has(state), "ruch %s -> %s da się cofnąć" % [state, next])


## Osiągalne stany: (kratka stojąca za obszar, maska latarni).
func _explore(may_take_back: bool) -> Dictionary:
	var first := _state(_start, 0)
	var seen := {first: true}
	var queue: Array[Vector3i] = [first]
	while not queue.is_empty():
		for next: Vector3i in _moves(queue.pop_back(), may_take_back):
			if not seen.has(next):
				seen[next] = true
				queue.append(next)
	return seen


func _moves(state: Vector3i, may_take_back: bool) -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	var lit := state.z
	for i in _lamps.size():
		var is_lit := bool(lit & (1 << i))
		if not RootLight.can_toggle(is_lit, _count(lit)) or (is_lit and not may_take_back):
			continue
		for step in STEPS:
			var spot := _lamps[i] + step
			if _floor.has(spot) and _state(spot, lit) == state:
				var next := _state(spot, lit ^ (1 << i))
				if not result.has(next):
					result.append(next)
	return result


func _state(cell: Vector2i, lit: int) -> Vector3i:
	var spot: Vector2i = _areas_for(lit)[cell]
	return Vector3i(spot.x, spot.y, lit)


func _reaches(states: Dictionary, target: Vector2i) -> bool:
	return states.keys().any(func(s: Vector3i) -> bool:
		return STEPS.any(func(step: Vector2i) -> bool:
			return _areas_for(s.z).get(target + step) == Vector2i(s.x, s.y)))


## Kratka -> pierwsza kratka jej obszaru, przy korzeniach otwartych przez latarnie `lit`.
func _areas_for(lit: int) -> Dictionary:
	if _areas.has(lit):
		return _areas[lit]
	var burning: Array[Vector2i] = []
	for i in _lamps.size():
		if lit & (1 << i):
			burning.append(_lamps[i])
	var closed := {}
	for gate in _gates:
		if not RootLight.is_open(gate, burning):
			for y in range(gate.position.y, gate.end.y):
				for x in range(gate.position.x, gate.end.x):
					closed[Vector2i(x, y)] = true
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
	_areas[lit] = area
	return area


static func _count(mask: int) -> int:
	var total := 0
	while mask > 0:
		total += mask & 1
		mask >>= 1
	return total
