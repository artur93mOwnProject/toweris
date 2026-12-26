extends TestCase
## Wybór celu na mapie i droga do niego przez przejścia (na danych prologu i na sztucznych).

const ROOM := "res://scenes/world/hero_room.tscn"
const GROUND := "res://scenes/world/house_ground.tscn"
const HOME := "res://scenes/world/home.tscn"
const FOREST := "res://scenes/world/forest_1.tscn"


func _context(flags: Array[String] = [], axe := false) -> TalkContext:
	return TalkContext.new(func(flag: String) -> bool: return flags.has(flag),
			func(_item: Item) -> bool: return axe)


func _exit_to(map: String, target: String) -> Rect2i:
	for exit in MapAtlas.info(map).exits:
		if exit.target == target:
			return exit.cells
	return Rect2i()


func test_quest_on_other_map_marks_the_way() -> void:
	var goals := GoalFinder.find(ROOM, MapAtlas.info, _context())
	assert_eq(goals.size(), 1)
	assert_eq(goals[0].cells, _exit_to(ROOM, GROUND))
	assert_eq(goals[0].marker, TalkRule.Marker.QUEST)


func test_quest_beats_nearer_pickup() -> void:
	var goals := GoalFinder.find(HOME, MapAtlas.info, _context())
	assert_eq(goals[0].cells, _exit_to(HOME, GROUND), "najpierw mama, nie siekiera")


func test_pickup_after_quest_accepted() -> void:
	var goals := GoalFinder.find(HOME, MapAtlas.info, _context(["quest_firewood"]))
	assert_eq(goals.size(), 1)
	assert_eq(goals[0].marker, TalkRule.Marker.PICKUP)
	assert_eq(goals[0].cells.size, Vector2i.ONE)


func test_all_logs_marked_with_axe() -> void:
	var context := _context(["quest_firewood", "axe_taken"], true)
	assert_eq(GoalFinder.find(FOREST, MapAtlas.info, context).size(), 3)


func test_no_goal_without_markers() -> void:
	assert_eq(GoalFinder.find(HOME, MapAtlas.info, _context(["quest_firewood", "axe_taken"])).size(), 0)


func test_absent_people_and_things_are_not_goals() -> void:
	var kohaku := "res://scenes/world/kohaku.tscn"
	var thanks := _context(["parcel_delivered", "old_boar_defeated", "boar_rewarded", "foreman_truth", "quest_amber"])
	var women := MapAtlas.info(kohaku).spots.filter(func(spot: MapInfo.Spot) -> bool:
		return spot.talk.marker(thanks) == TalkRule.Marker.TURN_IN and spot.talk.resource_path.contains("miner_woman"))
	assert_eq(women.size(), 2, "górniczka przy ognisku i ta po walce")
	assert_eq(women.filter(func(spot: MapInfo.Spot) -> bool: return spot.is_present(thanks.has_flag)).size(), 1)
	var heart := MapAtlas.info("res://scenes/world/hollow_3.tscn").spots
	assert_false(heart.any(func(spot: MapInfo.Spot) -> bool:
		return spot.talk.resource_path.contains("tired_boar") and spot.is_present(_context().has_flag)), "zmęczony odyniec dopiero po walce")


func test_closed_exit_is_not_a_way() -> void:
	var info := MapInfo.new()
	info.exits.append(MapInfo.Exit.new(Rect2i(0, 0, 1, 1), GROUND, "gate"))
	var info_of := func(path: String) -> MapInfo: return info if path == "a" else MapAtlas.info(path)
	assert_eq(GoalFinder.find("a", info_of, _context()).size(), 0)
	assert_eq(GoalFinder.find("a", info_of, _context(["gate"])).size(), 1)
