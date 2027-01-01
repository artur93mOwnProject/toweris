extends TestCase
## Stolica Wakaba, sala Gildii i plac egzaminu: przejścia tam i z powrotem, dojście do dzwonu i tablicy, miejsce na walki
## w poziomie i w pionie, drzwi tylko tam, gdzie da się wejść, tłumaczenia. Demo kończy się tam, gdzie dotąd.

const WAKABA := "res://scenes/world/wakaba.tscn"
const GUILD := "res://scenes/world/guild.tscn"
const ARENA := "res://scenes/world/arena.tscn"
const CAMP := "res://scenes/world/camp.tscn"
const KOHAKU := "res://scenes/world/kohaku.tscn"
const MAPS: Array[String] = [WAKABA, GUILD, ARENA]
const VIEW := Vector2(480, 270)
const OPPONENT := Vector2i(22, 15)  ## jak w build_arena.gd
const QUEUE_END := Vector2i(47, 28)  ## jak w build_wakaba.gd
const MAX_HEROES := 2
const MAX_MONSTERS := 4

var _maps := {}  # ścieżka -> mapa


func before_each() -> void:
	for path: String in MAPS + [CAMP, KOHAKU]:
		_maps[path] = (load(path) as PackedScene).instantiate()


func after_each() -> void:
	for map: Node in _maps.values():
		map.free()
	_maps.clear()


func test_doors_work_both_ways() -> void:
	for pair: Array in [[WAKABA, GUILD], [GUILD, ARENA]]:
		var there := _exit(pair[0], pair[1])
		var back := _exit(pair[1], pair[0])
		assert_true(there != null and back != null, "%s w obie strony" % [pair])
		assert_eq(there.is_locked(), pair[1] == ARENA, "na plac dopiero po próbie dzwonu")
		assert_false(back.is_locked(), "powrót otwarty")
		assert_true(_touches(there, back.spawn_cell), "powrót staje przy tych samych drzwiach: %s" % [pair])
		assert_true(_touches(back, there.spawn_cell), "wejście staje przy tych samych drzwiach: %s" % [pair])


func test_one_way_road_from_the_camp() -> void:
	var road := _exit(WAKABA, CAMP)
	assert_true(road.is_locked() and road.locked_dialogue != null, "droga do obozu zamknięta kwestią bohatera")
	var packed := (load("res://scenes/world/road.tscn") as PackedScene).instantiate()
	var last := packed.get_node("ExitCapital") as MapExit
	assert_true(last.target_map == WAKABA and not last.is_ending, "z traktu idzie się do stolicy")
	packed.free()


func test_everything_can_be_reached_and_talked_to() -> void:
	for path in MAPS:
		var reach := _reach(path)
		for child: Node in _maps[path].get_children():
			if child is Interactable:
				var thing := child as Interactable
				assert_true(thing.talk != null, "%s bez rozmowy" % thing.name)
				var spots := thing.covered_cells()
				for offset in thing.reach_cells:
					spots.append(thing.cell + offset)
				assert_true(spots.any(func(c: Vector2i) -> bool: return StrollPlan.DIRECTIONS.any(
						func(d: Vector2i) -> bool: return reach.has(c + d))), "%s: nie da się podejść" % thing.name)
	assert_true(_maps[GUILD].has_node("HanatakaBell") and _maps[WAKABA].has_node("ExamBoard"))


func test_bell_has_room_in_front() -> void:
	var reach := _reach(GUILD)
	var bell := _maps[GUILD].get_node("HanatakaBell") as Interactable
	for cell in bell.covered_cells():
		assert_true(reach.has(cell + Vector2i.DOWN) and reach.has(cell + Vector2i.DOWN * 2), "wolne miejsce przed dzwonem: %s" % cell)


func test_queue_waits_for_one_more() -> void:
	var reach := _reach(WAKABA)
	assert_true(reach.has(QUEUE_END), "koniec kolejki wolny")
	assert_true(reach.has(QUEUE_END + Vector2i.RIGHT) and reach.has(QUEUE_END + Vector2i.DOWN))


func test_capital_is_bigger_and_busier_than_kohaku() -> void:
	var size := MapCollision.new(_maps[WAKABA]).bounds.get_area()
	assert_true(size > MapCollision.new(_maps[KOHAKU]).bounds.get_area())
	var now := func(n: Node) -> bool: return n is Townsperson and n.appears_with.is_empty()
	var here: int = _maps[WAKABA].get_children().filter(now).size()
	assert_true(here > _maps[KOHAKU].get_children().filter(now).size(), "mieszkańców: %d" % here)


## Drzwi widać tylko tam, gdzie da się wejść: każdy otwór w ścianie w zasięgu bohatera to otwarte przejście.
func test_every_door_can_be_entered() -> void:
	var reach := _reach(WAKABA)
	var open := {}
	for child: Node in _maps[WAKABA].get_children():
		if child is MapExit:
			assert_true(not child.is_locked() or child.locked_dialogue != null, "%s milczy" % child.name)
			if not child.is_locked():
				open[Grid.to_cell(child.position)] = true
	for child: Node in _maps[WAKABA].get_children():
		if child is MapObject and not child.openings.is_empty() and reach.has(child.cell + Vector2i.DOWN):
			assert_true(open.has(child.cell), "%s: drzwi, które nic nie otwierają" % child.name)


## Obrazy na ziemi leżą pod postaciami, a girlandy nad nimi.
func test_garlands_hang_over_and_ring_lies_under_people() -> void:
	assert_true((_maps[WAKABA].get_node("LeafMast/Garlands") as Sprite2D).z_index > 0, "girlandy nad głowami")
	for pair: Array in [[WAKABA, "GarlandsShadow"], [ARENA, "RootRing"]]:
		var picture := _maps[pair[0]].get_node(pair[1]) as Sprite2D
		assert_eq(picture.position, Vector2.ZERO, "%s sortuje się pod postaciami" % picture.name)
		assert_eq(picture.z_index, 0)
	var ring := _maps[ARENA].get_node("RootRing") as Sprite2D
	assert_true(Rect2(ring.offset, ring.texture.get_size()).has_point(Grid.to_position(OPPONENT)), "przeciwnik stoi na ringu")


func test_ring_fits_fights_across_and_along() -> void:
	_clear_ring()
	var reach := _reach(ARENA)
	var opponent := Grid.to_position(OPPONENT)
	assert_true(reach.has(OPPONENT), "miejsce przeciwnika jest wolne")
	var bounds := MapCollision.new(_maps[ARENA]).bounds
	var rect := Rect2(bounds.position * Grid.TILE_SIZE, bounds.size * Grid.TILE_SIZE)
	for vertical: bool in [false, true]:
		var best := BattleFormation.all().filter(func(f: BattleFormation) -> bool: return f.vertical == vertical)[0] as BattleFormation
		for heroes in range(1, MAX_HEROES + 1):
			for monsters in range(1, MAX_MONSTERS + 1):
				var arena := BattleArena._build(best, opponent + Vector2(0, Grid.TILE_SIZE / 2.0) - best.aim(), Vector2i.ZERO, rect, VIEW, heroes, monsters)
				var what := "%s, %d na %d" % ["pion" if vertical else "poziom", heroes, monsters]
				assert_true(arena._all_stand(reach) and arena._has_elbow_room(reach), "%s: miejsce dla wszystkich" % what)
				assert_true(arena._clear_way(reach), "%s: wolna droga" % what)
				if not vertical or monsters < 4:
					assert_true(arena._on_screen(VIEW), "%s: na ekranie" % what)
				_assert_audience_outside(arena.field(), what)


func test_fight_starts_in_the_ring_from_every_side() -> void:
	_clear_ring()
	var reach := _reach(ARENA)
	var bounds := MapCollision.new(_maps[ARENA]).bounds
	var rect := Rect2(bounds.position * Grid.TILE_SIZE, bounds.size * Grid.TILE_SIZE)
	for side in MapReach.DIRECTIONS:
		var arena := BattleArena.layout(Grid.to_position(OPPONENT + side), Grid.to_position(OPPONENT), rect, VIEW,
				func(c: Vector2i) -> bool: return reach.has(c), MAX_HEROES, 1)
		assert_true(arena._all_stand(reach) and arena._clear_way(reach), "od strony %s" % side)
		_assert_audience_outside(arena.field(), "od strony %s" % side)


func test_dev_start_stands_on_the_road() -> void:
	var start := DevStart.from_args(PackedStringArray(["--wakaba"]))
	assert_eq(start.map, WAKABA)
	assert_true(_reach(WAKABA).has(start.spawn))
	assert_true(start.flags.has("red_petal_seen"), "po nocy w obozie")


func test_places_have_names_and_music() -> void:
	var soundtrack: Soundtrack = load("res://data/audio/soundtrack.tres")
	for path in MAPS:
		assert_translated(SaveSummary.place_key(path), "nazwa miejsca")
		var tune := soundtrack.music_for(path, Soundtrack.Mood.NONE)
		assert_true(ResourceLoader.exists("res://assets/audio/music/%s.res" % tune), "%s bez muzyki" % path)


func test_every_line_is_translated() -> void:
	for path in MAPS:
		for child: Node in _maps[path].get_children():
			var dialogues: Array[Dialogue] = []
			if child is Interactable:
				for rule: TalkRule in child.talk.rules:
					dialogues.append(rule.dialogue)
			elif child is MapExit and child.locked_dialogue != null:
				dialogues.append(child.locked_dialogue)
			for dialogue in dialogues:
				for line in dialogue.lines:
					assert_translated(line.text, child.name)
					if not line.speaker.is_empty():
						assert_translated(line.speaker, child.name)


## Rywale czekają na środku ringu; na czas walki każdego zastępuje potwór, więc nie zajmują miejsca.
## Pary na świt przychodzą dopiero po walkach.
func _clear_ring() -> void:
	for child: Node in _maps[ARENA].get_children():
		if child is Townsperson and (Grid.to_cell(child.position) == OPPONENT or child.appears_with == "exam_dawn"):
			child.free()


func _assert_audience_outside(field: Rect2, what: String) -> void:
	for child: Node in _maps[ARENA].get_children():
		if child is Townsperson and child.appears_with != "exam_dawn":  # pary zbierają się tu dopiero po walkach
			assert_false(field.has_point(child.position), "%s: %s na polu walki" % [what, child.name])


func _exit(from: String, target: String) -> MapExit:
	for child: Node in _maps[from].get_children():
		if child is MapExit and child.target_map == target:
			return child
	return null


## Czy kratka leży tuż przy przejściu, ale nie na nim.
func _touches(exit: MapExit, cell: Vector2i) -> bool:
	var area := Rect2i(Grid.to_cell(exit.position), exit.area.size)
	return not area.has_point(cell) and StrollPlan.DIRECTIONS.any(func(d: Vector2i) -> bool: return area.has_point(cell + d))


func _reach(path: String) -> Dictionary:
	var collision := MapCollision.new(_maps[path])
	return MapReach.reachable(collision.hero_cell, collision.bounds, collision.is_walkable)
