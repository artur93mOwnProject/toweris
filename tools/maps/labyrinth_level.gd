class_name LabyrinthLevel
extends CaveLevel
## Mapa labiryntu w korzeniach Hanataki: to samo wycinanie komór i tuneli co w sztolniach (CaveLevel), ale z rzeczami
## dla dwojga: płyty i ich zapory, szczeliny z dźwignią w niszy, nasiona nad sokiem, przejścia tylko z towarzyszem.
## Widać obraz z tools/art/paint_labyrinth.py. Nazw typów z autoloadami gry tu nie ma, bo generator ich nie zna.

const MAZE := "labyrinth/"
const NIGHT_AMBIENCE := "res://scenes/world/ambience/labyrinth_ambience.tscn"
const PARTNER := "res://scenes/world/npcs/partner_asebi.tscn"
const PAIR_EXIT := "res://scripts/world/partner/pair_exit.gd"
const VEIN := "res://scripts/puzzles/sap_vein.gd"
const REMARK := "res://scripts/world/partner/spot_remark.gd"
const DIALOGUE := "res://data/dialogues/%s.tres"
const GROWTH := {"labyrinth/sprout_1": 0.02, "labyrinth/sprout_2": 0.025, "labyrinth/sprout_3": 0.02, "labyrinth/moon_flower": 0.02, "hollow/glow_shroom": 0.012}
const SEED_DROP := 2  ## tyle rzędów pod północną ścianą stoi węzeł nasiona w korytarzu biegnącym w bok
const EXIT_VALUES: Array[String] = ["area", "target_map", "spawn_cell", "spawn_facing", "open_flag", "locked_dialogue"]



var _edges: Array[Rect2i] = []  # przejścia na krawędziach


## Płyta obwodu `circuit` i żyłka soku do zapory albo rzeczy na kratce `leads_to`.
func add_plate(node_name: String, c: Vector2i, circuit: String, wait_flag: String, leads_to: Vector2i) -> void:
	assert(is_floor(c), "%s w ścianie" % node_name)
	place(MAZE + "root_plate", node_name, c, {"circuit": circuit, "wait_flag": wait_flag})
	add_vein(node_name + "Vein", c, leads_to, {"circuit": circuit})


## Zapora z młodych korzeni w poprzek korytarza; `latch` = flaga, po której zostaje otwarta (zapora dla dwojga).
func add_plate_gate(node_name: String, c: Vector2i, along: Vector2i, circuit: String, latch := "") -> void:
	_add_roots(MAZE + "plate_gate", node_name, c, along,
			{"circuit": circuit, "needs_all": not latch.is_empty(), "calm_flag": latch})


## Korzenie, które puszczają dopiero po fladze `flag` (skrót, wyjście za strażnikiem).
func add_shut_roots(node_name: String, c: Vector2i, along: Vector2i, flag: String) -> void:
	_add_roots(MAZE + "shut_roots", node_name, c, along, {"calm_flag": flag})


## Szczelina w ścianie nad `below` i dźwignia w niszy za nią. Zwraca kratkę podłogi przed szczeliną.
func add_crevice(node_name: String, below: Vector2i, lever: Vector2i, flag: String, swings := false) -> Vector2i:
	var door := top_floor(below)
	var landing := door + Vector2i.UP
	while not is_floor(landing):
		landing += Vector2i.UP
		assert(landing.y > 0, "%s: nad szczeliną nie ma niszy" % node_name)
	assert(is_floor(lever), "%s: dźwignia w ścianie" % node_name)
	place(MAZE + ("swing_lever" if swings else "root_lever"), node_name + "Lever", lever, {"flag": flag})
	place(MAZE + "crevice", node_name, door + Vector2i.UP, {"lever_name": node_name + "Lever", "landing": landing})
	print("  ", node_name, " przed ", door, ", nisza ", landing)
	return door


## Sok w korytarzu, który osusza (albo zalewa) dźwignia, od ściany do ściany.
func add_sap(node_name: String, from: Vector2i, to: Vector2i, flag: String, when_set: bool) -> Rect2i:
	var area := _strip(from, to)
	_add_stream(MAZE + "sap_stream", node_name, area, {"lever_flag": flag, "flooded_when_set": when_set})
	return area


func add_sap_pool(node_name: String, area: Rect2i, flag: String) -> void:
	_add_stream(MAZE + "sap_stream", node_name, area, {"lever_flag": flag, "flooded_when_set": false})


## Strumień w poprzek drogi, a w nim miejsce na most (`bridge`: kratki mapy).
func add_river(node_name: String, from: Vector2i, to: Vector2i, bridge: Rect2i, seed_flag: String) -> void:
	var area := _strip(from, to)
	assert(area.encloses(bridge), "%s: most poza strumieniem" % node_name)
	_add_stream(MAZE + "seed_bridge", node_name, area,
			{"seed_flag": seed_flag, "bridge": Rect2i(bridge.position - area.position, bridge.size)})


## Korzeń z nasionem nad strumieniem; celuje się z kratek `aim_from`, patrząc w kierunku `look`.
func add_seed(node_name: String, c: Vector2i, aim_from: Array[Vector2i], look: Vector2i, falls_to: Vector2, seed_flag: String) -> void:
	var reach: Array[Vector2i] = []
	assert(not aim_from.is_empty(), "%s: nie ma skąd celować" % node_name)
	for spot in aim_from:
		assert(is_floor(spot), "%s: nie ma skąd celować" % node_name)
		reach.append(spot + look - c)
	var pod := place(MAZE + "seed_pod", node_name, c, {"seed_flag": seed_flag, "reach_cells": reach})
	pod.set("landing", falls_to - pod.position)


## Nasiono nad strumieniem w poprzek korytarza biegnącego w bok: korzeń wisi pod północną ścianą.
func add_side_seed(node_name: String, bridge: Rect2i, look: Vector2i, seed_flag: String) -> void:
	var bank_x := bridge.position.x - 1 if look == Vector2i.RIGHT else bridge.end.x
	var bank: Array[Vector2i] = []
	for y in range(bridge.position.y - 1, bridge.end.y + 1):
		if is_floor(Vector2i(bank_x, y)):
			bank.append(Vector2i(bank_x, y))
	var middle := bridge.position + bridge.size / 2
	add_seed(node_name, Vector2i(middle.x, top_floor(middle).y + SEED_DROP), bank, look, middle_of(bridge), seed_flag)


## Środek prostokąta kratek w pikselach.
static func middle_of(area: Rect2i) -> Vector2:
	return (Vector2(area.position) + Vector2(area.size) / 2.0) * Grid.TILE_SIZE


func add_flower(node_name: String, c: Vector2i, flag: String) -> void:
	assert(is_floor(c), "%s w ścianie" % node_name)
	place(MAZE + "light_flower", node_name, c, {"lit_flag": flag})


## Żyłka soku po podłodze, najkrótszą drogą.
func add_vein(node_name: String, from: Vector2i, to: Vector2i, source: Dictionary) -> void:
	var cells := StrollPlan.find_path(from, to, is_floor)
	assert(not cells.is_empty(), "%s: brak drogi" % node_name)
	cells.push_front(from)
	var points := PackedVector2Array()
	for i in cells.size():
		if i == 0 or i == cells.size() - 1 or cells[i + 1] - cells[i] != cells[i] - cells[i - 1]:
			points.append(Grid.to_position(cells[i]))
	var vein := Node2D.new()
	vein.name = node_name
	vein.set_script(load(VEIN))
	vein.set("points", points)
	for key: String in source:
		vein.set(key, source[key])
	root.add_child(vein)
	vein.owner = root


## Uwaga na kratkach `area`, raz w grze.
func add_remark(node_name: String, area: Rect2i, dialogue: String, needs := "", skip := "") -> void:
	var remark := Node.new()
	remark.name = node_name
	remark.set_script(load(REMARK))
	remark.set("area", area)
	remark.set("dialogue", load(DIALOGUE % dialogue))
	remark.set("once_flag", dialogue + "_seen")
	remark.set("needs_flag", needs)
	remark.set("skip_flag", skip)
	root.add_child(remark)
	remark.owner = root


## Wyjście na krawędzi `side`, tylko we dwoje. Zwraca kratkę, na którą się przychodzi z drugiej strony.
func add_way_on(node_name: String, side: Vector2i, target: String, spawn: Vector2i, open_flag := "") -> Vector2i:
	var edge := open_edge(side)
	assert(edge.has_area(), "%s: tunel nie dochodzi do krawędzi" % node_name)
	_edges.append(edge)
	var exit := add_exit(node_name, edge, target, spawn, side, DIALOGUE % "maze_guarded" if not open_flag.is_empty() else "", open_flag)
	var values := EXIT_VALUES.map(func(key: String) -> Variant: return exit.get(key))
	exit.set_script(load(PAIR_EXIT))
	for i in EXIT_VALUES.size():
		exit.set(EXIT_VALUES[i], values[i])
	exit.set("alone_dialogue", load(DIALOGUE % "maze_alone"))
	return arrival_cell(edge, side)


## Droga powrotna na dole mapy: zawsze otwarta, więc zawsze można się wycofać. Z bramą z korzeni albo bez.
func add_way_back(node_name: String, target: String, spawn: Vector2i, with_arch: bool) -> Vector2i:
	var edge := open_edge(Vector2i.DOWN)
	_edges.append(edge)
	add_exit(node_name, edge, target, spawn, Vector2i.DOWN)
	var arrival := arrival_cell(edge, Vector2i.DOWN)
	if with_arch:
		place(MAZE + "root_arch", "RootArch", Vector2i(arrival.x, size.y - 1))
	return arrival


## Kratki, które muszą zostać puste (miejsce na scenkę): sama podłoga, bez rzeczy i roślin.
func keep_open(what: String, area: Rect2i) -> void:
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			assert(is_floor(Vector2i(x, y)) and not _blocked.has(Vector2i(x, y)), "%s: zajęta kratka %s" % [what, Vector2i(x, y)])
	reserve(area)
	print(what, ": kratki ", area.position, " - ", area.end - Vector2i.ONE)


## Postać z fabuły (scenes/world/npcs/), która jest na mapie od flagi `appears` do flagi `leaves`.
func add_story_person(scene: String, c: Vector2i, facing: Vector2i, appears: String, leaves: String) -> void:
	assert(is_floor(c), "%s w ścianie" % scene)
	var person := add_object("res://scenes/world/npcs/%s.tscn" % scene, c)
	person.name = scene.to_pascal_case()
	person.set("glances", [facing] as Array[Vector2i])
	person.set("appears_with", appears)
	person.set("leaves_with", leaves)


## Strażnik mapy (nie chodzi), jeśli jego scena już jest, i znacznik jego miejsca dla scenek.
func add_guardian(scene: String, c: Vector2i) -> void:
	var place_mark := Marker2D.new()
	place_mark.name = "GuardianPlace"
	place_mark.position = Grid.to_position(c)
	root.add_child(place_mark)
	place_mark.owner = root
	if not ResourceLoader.exists(MONSTER % scene):
		print("Strażnika jeszcze nie ma: ", MONSTER % scene)
		return
	add_monster(MONSTER % scene, "Guardian", c).set("wander", false)


func finish(map_name: String, start: Vector2i) -> void:
	for plant: String in GROWTH:
		scatter(OBJ + plant + ".tscn", GROWTH[plant])
	report_leaks(start, _edges)
	var ambience: Node = (load(NIGHT_AMBIENCE) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	root.add_child(ambience)
	ambience.owner = root
	CavePainting.dress(self, map_name)
	assert(is_floor(start + Vector2i.LEFT))
	var partner := add_object(PARTNER, start + Vector2i.LEFT)
	partner.name = "Partner"
	add_hero(start)
	save("res://scenes/world/%s.tscn" % map_name)


func _add_roots(scene: String, node_name: String, c: Vector2i, along: Vector2i, values: Dictionary) -> void:
	var area := span(c, along)
	values["footprint"] = Rect2i(Vector2i.ZERO, area.size)
	place(scene, node_name, area.position, values)
	reserve(area)
	print("  ", node_name, " ", area)


func _add_stream(scene: String, node_name: String, area: Rect2i, values: Dictionary) -> void:
	values["footprint"] = Rect2i(Vector2i.ZERO, area.size)
	place(scene, node_name, area.position, values)
	floods.append(area)
	reserve(area)
	print("  ", node_name, " ", area)


## Kratki korytarza od `from` do `to`, szerokie od ściany do ściany.
func _strip(from: Vector2i, to: Vector2i) -> Rect2i:
	var along := (to - from).sign()
	var across := Vector2i(absi(along.y), absi(along.x))
	var area := span(from, across)
	var at := from
	while at != to:
		at += along
		area = area.merge(span(at, across))
	return area
