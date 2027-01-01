extends TestCase
## Testy startu od środka fabuły (`-- --boss`): wybór pliku z argumentów, flagi, plecak, broń i PD.

const AXE := preload("res://data/items/axe.tres")
const FIREWOOD := preload("res://data/items/firewood.tres")
const HERO_STATS := preload("res://data/battlers/hero.tres")


func test_dash_name_points_to_dev_start_file() -> void:
	assert_eq(DevStart.paths_for(PackedStringArray(["--boss"])), ["res://data/dev_starts/boss.tres"] as Array[String])


func test_ignores_tool_args_and_plain_words() -> void:
	var args := PackedStringArray(["/tmp/shots", "still down:1", "--scale=2", "--../secret", "-x"])
	assert_eq(DevStart.paths_for(args), [] as Array[String])


func test_boss_start_exists_and_unknown_name_gives_nothing() -> void:
	assert_true(DevStart.from_args(PackedStringArray(["--boss"])) != null, "data/dev_starts/boss.tres")
	assert_eq(DevStart.from_args(PackedStringArray(["--collisions"])), null)


func test_story_sets_flags_and_fills_backpack() -> void:
	var start := _start()
	var flags: Array[String] = []
	var inventory := Inventory.new()
	start.apply_story(func(flag: String) -> void: flags.append(flag), inventory)
	assert_eq(flags, ["firewood_collected"] as Array[String])
	assert_eq(inventory.count(FIREWOOD), 3)
	assert_true(inventory.has(AXE), "broń do założenia trafia najpierw do plecaka")


func test_party_gets_weapon_and_xp() -> void:
	var start := _start()
	var inventory := Inventory.new()
	start.apply_story(func(_flag: String) -> void: pass, inventory)
	var hero := Battler.new(HERO_STATS)
	start.apply_party([hero] as Array[Battler], inventory)
	assert_eq(hero.equipment.weapon, AXE)
	assert_false(inventory.has(AXE), "założona broń nie leży w plecaku")
	assert_eq(hero.level, 2)


func test_empty_party_is_left_alone() -> void:
	_start().apply_party([] as Array[Battler], Inventory.new())  # bez błędu


func test_boss_start_is_right_before_the_ambush() -> void:
	var boss := DevStart.from_args(PackedStringArray(["--boss"]))
	assert_true(boss.flags.has("firewood_collected"), "zasadzka czeka na zebrane drewno")
	assert_false(boss.flags.has("king_slime_defeated"))
	assert_true(ResourceLoader.exists(boss.map), boss.map)
	assert_eq(boss.equip, [AXE] as Array[Item], "Potężne cięcie wymaga broni siecznej")


func test_village_start_can_shop_right_away() -> void:
	var village := DevStart.from_args(PackedStringArray(["--village"]))
	assert_eq(village.gold, 40)
	assert_eq(village.equip, [AXE] as Array[Item], "bohater po prologu ma siekierę")


func _start() -> DevStart:
	var start := DevStart.new()
	start.flags = ["firewood_collected"] as Array[String]
	start.items = [FIREWOOD, FIREWOOD, FIREWOOD] as Array[Item]
	start.equip = [AXE] as Array[Item]
	start.xp = 10
	return start


func test_level_argument_raises_party_level() -> void:
	var args := PackedStringArray(["--maze1", "--level=20"])
	assert_eq(DevStart.level_from_args(args), 20)
	assert_eq(DevStart.level_from_args(PackedStringArray(["--maze1"])), 0)
	var hero := Battler.new(HERO_STATS)
	_start().apply_party([hero] as Array[Battler], Inventory.new(), 20)
	assert_eq(hero.level, 20)
	assert_eq(hero.hp, hero.max_hp())
