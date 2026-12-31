extends TestCase
## Karta Cruxera: potwory, odkryte żywioły i dopisek egzaminatora.


func _stats(id: String) -> BattlerStats:
	return SaveAssets.battler(id)


func test_people_are_not_monsters_and_bosses_come_last() -> void:
	var bestiary := Bestiary.new()
	for id: String in ["old_boar", "hooded", "slime", "candidate_hammer", "candidate_archer", "wolf"]:
		bestiary.see(_stats(id))
	assert_eq(CruxerRecord.monsters(bestiary), [_stats("slime"), _stats("wolf"), _stats("old_boar")])


func test_only_discovered_elements_are_shown() -> void:
	var bestiary := Bestiary.new()
	var slime := _stats("slime")
	bestiary.see(slime)
	var weak := slime.weak_to[0]
	assert_eq(CruxerRecord.found(bestiary, slime, Element.Affinity.WEAK), [])
	bestiary.reveal(slime, weak)
	assert_eq(CruxerRecord.found(bestiary, slime, Element.Affinity.WEAK), [weak])
	assert_eq(CruxerRecord.found(bestiary, slime, Element.Affinity.RESIST), [])


func test_remark_remembers_the_choice() -> void:
	assert_eq(CruxerRecord.remark(func(_f: String) -> bool: return false), "")
	for flag: String in CruxerRecord.REMARKS:
		var key := CruxerRecord.remark(func(f: String) -> bool: return f == flag)
		assert_eq(key, CruxerRecord.REMARKS[flag])
		assert_translated(key)


func test_card_texts_are_translated() -> void:
	for key: String in ["CARD_TITLE", "CARD_BLOOM", "CARD_FLOOR", "CARD_SEALS", "CARD_BESTIARY", "CARD_NO_MONSTERS", "CARD_BOSS",
			"CARD_WEAK", "CARD_RESISTS", "CARD_HINT_CLOSE", "HERO_HINT_CARD", "HERO_HINT_CARD_PARTY", "ITEM_LEAF", "CHAPTER_END_LEAF",
			"QUEST_DOOR3_LEAF", "NAME_GORO", "NAME_MOKU", "NAME_SAYO", "MAP_TREE_DOOR"]:
		assert_translated(key)
