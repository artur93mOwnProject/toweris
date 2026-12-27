extends TestCase
## Słoneczne ruiny: promień zawsze świeci, lustra otwierają po jednej wnęce, na początku obie są zamknięte,
## a skrzynie i rzeźba nie przejmują celu zadania.

const WORLD := "res://scenes/world/world.tscn"
const RUINS := "res://scenes/world/ruins.tscn"
const TALKS: Array[Talk] = [
	preload("res://data/talks/ruins_lens.tres"), preload("res://data/talks/ruins_carving.tres"),
	preload("res://data/talks/ruins_chest_west.tres"), preload("res://data/talks/ruins_chest_east.tres"),
]

var _map: Node


func before_each() -> void:
	_map = (load(RUINS) as PackedScene).instantiate()


func after_each() -> void:
	_map.free()


func test_way_there_and_back() -> void:
	var world := (load(WORLD) as PackedScene).instantiate()
	var there := world.get_node("ExitRuins") as MapExit
	var back := _map.get_node("ExitWorld") as MapExit
	assert_eq(there.target_map, RUINS)
	assert_eq(there.spawn_cell, MapCollision.new(_map).hero_cell)
	var door := Grid.to_cell(there.position)
	assert_eq(back.spawn_cell, door + Vector2i.DOWN, "powrót przed ruiny")
	var collision := MapCollision.new(world)
	var reach := MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable)
	assert_true(reach.has(back.spawn_cell) and reach.has(door), "droga z wioski dochodzi do ruin")
	world.free()


func test_both_niches_start_closed_and_open_one_at_a_time() -> void:
	assert_eq(_open([]), [false, false], "na początku")
	assert_eq(_open(["MirrorStart", "MirrorWest"]), [true, false], "zachód")
	assert_eq(_open(["MirrorStart", "MirrorMiddle", "MirrorEast"]), [false, true], "wschód")


func test_any_setting_opens_at_most_one_niche() -> void:
	var names := _mirrors().map(func(m: AmberMirror) -> String: return String(m.name))
	assert_eq(names.size(), 4)
	for mask in 16:
		var turned := range(4).filter(func(i: int) -> bool: return mask & (1 << i)).map(func(i: int) -> String: return names[i])
		assert_false(_open(turned) == [true, true], str(turned))


func test_lens_never_goes_out() -> void:
	var lens := _map.get_node("SunLens") as SunLens
	assert_true(lens.is_lit())
	assert_false(lens.use(), "tylko rozmowa")


func test_treasure_does_not_steal_the_quest_goal() -> void:
	for talk in TALKS:
		for rule in talk.rules:
			assert_eq(rule.marker, TalkRule.Marker.NONE, talk.resource_path.get_file())
			for line in rule.dialogue.lines:
				assert_translated(line.text, "ruiny")
	assert_translated("MAP_RUINS", "nazwa miejsca")


func test_chests_give_once() -> void:
	for name: String in ["ChestWest", "ChestEast"]:
		var talk := (_map.get_node(name) as Interactable).talk
		var flags := {}
		var context := TalkContext.new(func(flag: String) -> bool: return flags.has(flag))
		var first := talk.pick(context)
		assert_true(first.gives_gold > 0 or first.gives_item != null, name)
		flags[first.sets_flag] = true
		var second := talk.pick(context)
		assert_true(second.gives_gold == 0 and second.gives_item == null, "%s tylko raz" % name)


func _mirrors() -> Array:
	return _map.get_children().filter(func(node: Node) -> bool: return node is AmberMirror)


## Czy [zachodnie, wschodnie] korzenie są otwarte, gdy lustra `turned` są przestawione.
func _open(turned: Array) -> Array:
	var mirrors := {}
	for mirror: AmberMirror in _mirrors():
		mirrors[Grid.to_cell(mirror.position)] = mirror.starts_slash != turned.has(String(mirror.name))
	var lens := _map.get_node("SunLens") as SunLens
	var walls := _map.get_node("Obstacles") as TileMapLayer
	var light := LightField.new([] as Array[Vector2i], {Grid.to_cell(lens.position): lens.beam}, mirrors,
			PuzzleMap.is_wall.bind(_map.get_node("Ground"), walls))
	return ["RootsWest", "RootsEast"].map(func(gate_name: String) -> bool:
		var gate := _map.get_node(gate_name) as RootGate
		return light.opens(Rect2i(Grid.to_cell(gate.position) + gate.footprint.position, gate.footprint.size)))
