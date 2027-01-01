extends TestCase
## Zakończenie dema: droga do stolicy, ruch napisów końcowych i ich treść.

const PASSAGE := "res://scenes/world/passage.tscn"
const CAMP := "res://scenes/world/camp.tscn"
const ROAD := "res://scenes/world/road.tscn"
const WAKABA := "res://scenes/world/wakaba.tscn"
const KOHAKU := "res://scenes/world/kohaku.tscn"
const ENDING := "res://scenes/intro/demo_end.tscn"
const GUARD: Talk = preload("res://data/talks/guard.tres")

var _flags := {}


func before_each() -> void:
	_flags = {}


func test_guard_opens_the_road_after_the_boar() -> void:
	assert_eq(_guard_rule().sets_flag, "", "przed odyńcem droga zamknięta")
	_flags["boar_rewarded"] = true
	var rule := _guard_rule()
	assert_true(rule.ends_mission(), "rozmowa zapisuje grę")
	assert_eq(_goals().size(), 1, "znacznik celu przy strażniku")
	assert_false(_road().is_open(_has))
	_flags[rule.sets_flag] = true
	assert_true(_road().is_open(_has))
	assert_eq(_guard_rule().sets_flag, "")


func test_road_leads_to_the_capital() -> void:
	_assert_leads(CAMP, "ExitCapital", ROAD)
	_assert_leads(ROAD, "ExitCamp", CAMP)
	var map := (load(ROAD) as PackedScene).instantiate()
	var last := map.get_node("ExitCapital") as MapExit
	assert_false(last.is_ending, "demo nie kończy się już na drodze")
	assert_eq(last.target_map, WAKABA)
	var city := (load(WAKABA) as PackedScene).instantiate()
	var hero := city.get_node("Hero") as Node2D
	assert_eq(last.spawn_cell, Grid.to_cell(hero.position), "bohater wchodzi tam, gdzie zaczyna się mapa")
	map.free()
	city.free()


## Przejście `exit_name` z mapy `from` prowadzi na `to` i stawia bohatera na kratce, po której da się chodzić.
func _assert_leads(from: String, exit_name: String, to: String) -> void:
	var map := (load(from) as PackedScene).instantiate()
	var exit := map.get_node(exit_name) as MapExit
	assert_eq(exit.target_map, to, exit_name)
	var target := (load(to) as PackedScene).instantiate()
	var collision := MapCollision.new(target)
	assert_true(collision.is_walkable(exit.spawn_cell), "przybycie z " + exit_name)
	map.free()
	target.free()


func test_credits_roll_ends_after_all_text_leaves() -> void:
	var roll := CreditsRoll.new(270.0, 130.0)
	var ended := [0]
	roll.finished.connect(func() -> void: ended[0] += 1)
	assert_eq(roll.top(), 270.0, "start pod ekranem")
	roll.update(399.0 / CreditsRoll.SPEED)
	assert_false(roll.is_finished())
	roll.update(1.1 / CreditsRoll.SPEED)
	assert_true(roll.is_finished())
	roll.skip()
	assert_eq(ended[0], 1, "koniec tylko raz")


func test_held_key_speeds_the_roll_up() -> void:
	var slow := CreditsRoll.new(270.0, 100.0)
	var fast := CreditsRoll.new(270.0, 100.0)
	slow.update(1.0)
	fast.update(1.0, true)
	assert_true(fast.top() < slow.top())


func test_ending_has_texts_and_required_credits() -> void:
	var ending := (load(ENDING) as PackedScene).instantiate() as DemoEndScreen
	for slide in ending.sequence.slides:
		assert_true(slide.texture != null)
		assert_translated(slide.text, "kadr")
	assert_translated(DemoEndScreen.CARD_TITLE, "plansza")
	var lines: Array[String] = []
	for section in ending.credits.sections:
		assert_translated(section.heading, "nagłówek")
		lines.append_array(section.lines)
	assert_eq(lines[0], "Sunbloom Games", "autor na początku napisów")
	assert_true("Daniel Linssen" in lines, "licencja czcionki wymaga podania autora")
	assert_true(ResourceLoader.exists(ending.title_scene))
	assert_true(ending.feedback_url.begins_with("https://"), "adres strony dema")
	ending.free()


func _guard_rule() -> TalkRule:
	return GUARD.pick(TalkContext.new(_has))


func _goals() -> Array[MapGoal]:
	return GoalFinder.find(KOHAKU, MapAtlas.info, TalkContext.new(_has))


func _road() -> MapInfo.Exit:
	for exit in MapAtlas.info(KOHAKU).exits:
		if exit.target == PASSAGE:
			return exit
	return null


func _has(flag: String) -> bool:
	return _flags.has(flag)
