extends TestCase
## Zapis i odczyt każdego elementu stanu, przez prawdziwy tekst JSON (liczby wracają jako ułamkowe).


func _through_json(data: SaveData) -> SaveData:
	return SaveCodec.decode(JSON.parse_string(JSON.stringify(SaveCodec.encode(data))))


func _broken(key: String, value: Variant) -> SaveData:
	var source := SaveCodec.encode(SaveSamples.full())
	source[key] = value
	return SaveCodec.decode(source)


func test_place_on_the_map_comes_back() -> void:
	var data := _through_json(SaveSamples.full())
	assert_eq(data.map, "res://scenes/world/village.tscn")
	assert_eq(data.cell, Vector2i(12, 27))
	assert_eq(data.facing, Vector2i.LEFT)
	assert_almost(data.saved_at, 1766500000.25, 0.01)


func test_party_belongings_come_back() -> void:
	var data := _through_json(SaveSamples.full())
	assert_eq(data.inventory.items, SaveSamples.full().inventory.items, "kolejność i powtórzenia")
	assert_eq(data.wallet.gold, 37)


func test_story_and_knowledge_come_back() -> void:
	var data := _through_json(SaveSamples.full())
	assert_eq(data.flags, {"forest_guard_1_defeated": true, "forest_log_1_chopped": true})
	assert_eq(data.world_visits, SaveSamples.full().world_visits)
	var mushroom := SaveAssets.battler("mushroom")
	assert_true(data.bestiary.knows(mushroom, Element.Kind.FIRE))
	assert_true(data.bestiary.knows(mushroom, Element.Kind.WATER))
	assert_false(data.bestiary.knows(mushroom, Element.Kind.EARTH))


func test_hero_numbers_come_back() -> void:
	var hero := _through_json(SaveSamples.full()).party[0]
	assert_eq(hero.stats, SaveAssets.battler("hero"))
	assert_eq([hero.level, hero.xp, hero.hp, hero.sp, hero.skill_points, hero.bloom_stage], [2, 12, 3, 2, 4, 1])


func test_skills_ranks_and_empty_places_come_back() -> void:
	var skills := _through_json(SaveSamples.full()).party[0].skills
	var cleave := SaveAssets.skill("cleave")
	var mend := SaveAssets.skill("mend")
	assert_eq(skills.known, [mend, cleave, SaveAssets.skill("ember_slash")] as Array[Skill], "kolejność nauki")
	assert_eq(skills.rank(cleave), 2)
	assert_eq(skills.at(cleave.petal, 1, 1), cleave)
	assert_eq(skills.at(cleave.petal, 0, 0), null)
	assert_false(skills.is_prepared(mend), "miejsce opróżnione przez gracza zostaje puste")


func test_innate_skill_put_aside_stays_aside() -> void:
	assert_false(_through_json(SaveSamples.full()).party[0].skills.is_prepared(SaveAssets.skill("ember_slash")))


func test_old_save_gains_the_innate_fire_skill() -> void:
	var source := SaveCodec.encode(SaveSamples.full())
	var skills: Array = source.party[0].skills
	source.party[0].skills = skills.filter(func(entry: Dictionary) -> bool: return entry.id != "ember_slash")
	var hero := SaveCodec.decode(JSON.parse_string(JSON.stringify(source))).party[0]
	assert_true(hero.skills.is_prepared(SaveAssets.skill("ember_slash")))
	assert_eq(hero.skills.rank(SaveAssets.skill("cleave")), 2, "reszta bez zmian")


func test_worn_gear_comes_back_outside_the_bag() -> void:
	var data := _through_json(SaveSamples.full())
	assert_eq(data.party[0].equipment.weapon, SaveAssets.item("axe"))
	assert_false(data.inventory.has(SaveAssets.item("axe")))


func test_every_game_asset_can_be_saved() -> void:
	for dir: String in [SaveAssets.ITEMS, SaveAssets.SKILLS, SaveAssets.BATTLERS]:
		for file in ResourceLoader.list_directory(dir):
			var id := SaveAssets.id_of(load(dir + file), dir)
			assert_eq(SaveAssets._load(dir, id), load(dir + file), file)


func test_save_without_any_field_is_rejected() -> void:
	for key: String in SaveCodec.encode(SaveSamples.full()):
		var source := SaveCodec.encode(SaveSamples.full())
		source.erase(key)
		assert_eq(SaveCodec.decode(source), null, "bez pola " + key)


func test_hero_without_any_field_is_rejected() -> void:
	for key: String in BattlerCodec.encode(SaveSamples.hero()):
		var source := BattlerCodec.encode(SaveSamples.hero())
		source.erase(key)
		assert_eq(BattlerCodec.decode(source), null, "bez pola " + key)


func test_wrong_types_are_rejected() -> void:
	for key: String in SaveCodec.encode(SaveSamples.full()):
		assert_eq(_broken(key, null), null, key)
		assert_eq(_broken(key, true), null, key)
	assert_eq(_broken("party", [5]), null)
	assert_eq(_broken("party", []), null)
	assert_eq(_broken("cell", [1]), null)
	assert_eq(_broken("facing", [5, 5]), null)
	assert_eq(_broken("gold", NAN), null)


func test_other_versions_are_rejected() -> void:
	assert_eq(_broken("version", SaveCodec.VERSION + 1), null)
	assert_eq(_broken("version", 0), null)


func test_paths_outside_game_data_are_never_loaded() -> void:
	assert_eq(_broken("map", "../title/title"), null)
	assert_eq(_broken("map", "no_such_map"), null)
	assert_eq(SaveAssets.item("../skills/cleave"), null)
	assert_eq(SaveAssets.item("res://data/items/axe"), null)


func test_unknown_item_is_skipped() -> void:
	assert_eq(_broken("items", ["potion", "removed_item"]).inventory.items, [SaveAssets.item("potion")] as Array[Item])


func test_numbers_out_of_range_are_clamped() -> void:
	var source := BattlerCodec.encode(SaveSamples.hero())
	source["hp"] = 1e30
	source["level"] = -5
	source["bloom_stage"] = 99
	var hero := BattlerCodec.decode(source)
	assert_eq(hero.hp, hero.max_hp())
	assert_eq(hero.level, 1)
	assert_eq(hero.bloom_stage, SkillLoadout.STAGES - 1)


func test_parcel_mission_in_the_town_comes_back() -> void:
	var source := SaveSamples.full()
	source.map = "res://scenes/world/kohaku.tscn"
	source.flags = {"quest_parcel": true}
	source.inventory.add(SaveAssets.item("parcel"))
	var data := _through_json(source)
	assert_eq(data.map, "res://scenes/world/kohaku.tscn")
	assert_eq(data.flags, {"quest_parcel": true})
	assert_eq(data.inventory.count(SaveAssets.item("parcel")), 1)


func test_old_save_with_two_last_places_keeps_the_skill() -> void:
	var hero := Battler.new(SaveAssets.battler("hero"))
	hero.bloom_stage = SkillLoadout.SPECIAL_RING
	var source := BattlerCodec.encode(hero)
	var skill := SaveAssets.skill("cleave")
	source["skills"] = [{"id": "cleave", "rank": 1, "ring": SkillLoadout.SPECIAL_RING, "side": 1}]
	var decoded := BattlerCodec.decode(source)
	assert_true(decoded.skills.known.has(skill), "umiejętność nie ginie")
	assert_eq(decoded.skills.rank(skill), 1)
