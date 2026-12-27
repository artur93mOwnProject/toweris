extends TestCase
## Kohaku i pierwsza misja: wejście z mapy świata (otwiera je paczka od starca), droga pod korzeniem, paczka od przyjęcia
## do oddania, cel na mapie prowadzący ze sklepu do karczmarki.

const WORLD := "res://scenes/world/world.tscn"
const PASSAGE := "res://scenes/world/passage.tscn"
const KOHAKU := "res://scenes/world/kohaku.tscn"
const CAMP := "res://scenes/world/camp.tscn"
const SHOP := "res://scenes/world/shop.tscn"
const INN := "res://scenes/world/inn.tscn"
const PARCEL: Item = preload("res://data/items/parcel.tres")
const SHOPKEEPER: Talk = preload("res://data/talks/shopkeeper.tres")
const INNKEEPER: Talk = preload("res://data/talks/innkeeper.tres")


func test_town_opens_with_the_parcel() -> void:
	var exit := _exit(WORLD, KOHAKU)
	assert_true(exit != null, "do miasteczka wchodzi się prosto z mapy świata")
	assert_true(exit.is_open(func(flag: String) -> bool: return flag == "quest_parcel"))
	assert_false(exit.is_open(func(_flag: String) -> bool: return false))


func test_town_road_works_both_ways() -> void:
	var there := _exit(WORLD, KOHAKU)
	var back := _exit(KOHAKU, WORLD)
	assert_true(back != null and back.is_open(func(_flag: String) -> bool: return false), "powrót zawsze otwarty")
	assert_eq(_spawn(KOHAKU, WORLD), there.cells.position + Vector2i.DOWN, "powrót pod miasteczko na mapie świata")
	assert_true(back.cells.has_point(_spawn(WORLD, KOHAKU) + Vector2i.DOWN), "przybycie na południową drogę")


## Do stolicy idzie się na wylot przez korzeń: lewym wylotem od Kohaku, a prawy prowadzi do obozu kandydatów i z powrotem.
func test_passage_leads_to_the_other_side_of_the_root() -> void:
	var road := _exit(KOHAKU, PASSAGE)
	var west := _exit(PASSAGE, KOHAKU)
	var east := _exit(PASSAGE, CAMP)
	assert_true(west.cells.end.x < east.cells.position.x, "stolica leży na wschód od Kohaku")
	assert_true(west.cells.has_point(_spawn(KOHAKU, PASSAGE) + Vector2i.DOWN), "z Kohaku wchodzi się lewym wylotem")
	assert_true(road.cells.has_point(_spawn(PASSAGE, KOHAKU) + Vector2i.RIGHT), "powrót na wschodnią drogę")
	assert_eq(_spawn(PASSAGE, CAMP), _exit(CAMP, PASSAGE).cells.position + Vector2i.DOWN, "do obozu wychodzi się bramą")
	assert_true(east.cells.has_point(_spawn(CAMP, PASSAGE) + Vector2i.DOWN), "powrót z obozu prawym wylotem")


func test_inn_door_works_both_ways() -> void:
	var door := _exit(KOHAKU, INN)
	var back := _exit(INN, KOHAKU)
	assert_true(door != null and back != null, "drzwi karczmy w obie strony")
	assert_eq(_spawn(INN, KOHAKU), door.cells.position + Vector2i.DOWN, "wyjście pod drzwi karczmy")


func test_goal_leads_into_the_inn() -> void:
	var flags := {"prologue_done": true, "quest_firewood": true, "quest_parcel": true}
	var goals := GoalFinder.find(KOHAKU, MapAtlas.info, TalkContext.new(func(flag: String) -> bool: return flags.has(flag)))
	assert_eq(goals.size(), 1)
	assert_eq(goals[0].cells, _exit(KOHAKU, INN).cells)


func test_parcel_from_shop_to_inn() -> void:
	var flags := {"prologue_done": true, "sent_to_shop": true}
	var inventory := Inventory.new()
	var wallet := Wallet.new()
	var context := TalkContext.new(func(flag: String) -> bool: return flags.has(flag))
	var set_flag := func(flag: String) -> void: flags[flag] = true

	var ask := SHOPKEEPER.pick(context)
	assert_eq(ask.marker, TalkRule.Marker.QUEST, "starzec ma zadanie")
	ask.apply(inventory, wallet, set_flag)
	assert_eq(inventory.count(PARCEL), 1)
	assert_false(SHOPKEEPER.pick(context) == ask, "paczkę daje tylko raz")

	var delivery := INNKEEPER.pick(context)
	assert_eq(delivery.marker, TalkRule.Marker.TURN_IN)
	assert_true(delivery.ends_mission(), "oddanie robi autozapis")
	delivery.apply(inventory, wallet, set_flag)
	assert_eq(inventory.count(PARCEL), 0)
	assert_eq(wallet.gold, 15)
	assert_eq(INNKEEPER.pick(context).marker, TalkRule.Marker.NONE, "druga nagroda się nie należy")


func test_no_parcel_before_the_prologue_ends() -> void:
	var context := TalkContext.new(func(_flag: String) -> bool: return false)
	assert_false(SHOPKEEPER.pick(context).gives_item == PARCEL)


func test_goal_leads_from_the_shop_towards_the_inn() -> void:
	var flags := {"prologue_done": true, "quest_firewood": true, "quest_parcel": true}
	var goals := GoalFinder.find(SHOP, MapAtlas.info, TalkContext.new(func(flag: String) -> bool: return flags.has(flag)))
	assert_eq(goals.size(), 1)
	assert_eq(goals[0].marker, TalkRule.Marker.TURN_IN)
	assert_eq(goals[0].cells, _exit(SHOP, "res://scenes/world/village.tscn").cells, "cel: drzwi sklepu")


func _exit(map_path: String, target: String) -> MapInfo.Exit:
	for exit in MapAtlas.info(map_path).exits:
		if exit.target == target:
			return exit
	return null


## Kratka pojawienia się po przejściu z `map_path` do `target` (nie ma jej w spisie mapy).
func _spawn(map_path: String, target: String) -> Vector2i:
	var map := (load(map_path) as PackedScene).instantiate()
	var spawn := Vector2i(-1, -1)
	for child in map.get_children():
		if child is MapExit and child.target_map == target:
			spawn = child.spawn_cell
	map.free()
	return spawn
