extends TestCase
## Drużyna w zapisie gry: stary zapis z jedną osobą wczytuje się bez zmian, a Asebi wraca ze wszystkim, co ma.

const ASEBI := preload("res://data/companions/asebi.tres")
## Prawdziwy zapis sprzed drugiego bohatera (przykład z SaveSamples, zamrożony 2026-12-30). Nie aktualizować.
const OLD_SAVE := '''{"bestiary":{"mushroom":["FIRE","WATER"]},"cell":[12,27],"facing":[-1,0],"flags":["forest_guard_1_defeated","forest_log_1_chopped"],"gold":37,"items":["potion","firewood","potion"],"map":"village","party":[{"bloom_stage":1,"hp":3,"level":2,"skill_points":4,"skills":[{"id":"mend","rank":0,"ring":-1,"side":-1},{"id":"cleave","rank":2,"ring":1,"side":1},{"id":"ember_slash","rank":0,"ring":-1,"side":-1}],"sp":2,"stats":"hero","worn":["axe"],"xp":12}],"saved_at":1766500000.25,"version":1,"world_visits":[[56,70],[3,4]]}'''


func test_old_save_with_one_person_still_loads() -> void:
	var data := SaveCodec.decode(JSON.parse_string(OLD_SAVE))
	assert_true(data != null, "zapis się wczytuje")
	assert_eq(data.party.size(), 1, "nikt się nie dopisuje")
	var hero := data.party[0]
	assert_eq(hero.stats, SaveAssets.battler("hero"))
	assert_eq([hero.level, hero.xp, hero.hp, hero.sp], [2, 12, 3, 2])
	assert_eq(hero.equipment.weapon, SaveAssets.item("axe"))
	assert_eq(hero.skills.rank(SaveAssets.skill("cleave")), 2)
	assert_eq(data.wallet.gold, 37)


func test_companion_comes_back_with_needles_and_skills() -> void:
	var data := SaveSamples.full()
	var asebi := ASEBI.recruit(data.party[0])
	asebi.hp = 7
	asebi.skills.raise(SaveAssets.skill("numbing_needles"))
	data.party.append(asebi)
	var back := SaveCodec.decode(JSON.parse_string(JSON.stringify(SaveCodec.encode(data))))
	assert_eq(back.party.size(), 2)
	var member := back.party[1]
	assert_eq(member.stats, ASEBI.stats)
	assert_eq([member.level, member.xp, member.hp], [asebi.level, asebi.xp, 7])
	assert_eq(member.equipment.weapon, SaveAssets.item("needles"))
	for skill in ASEBI.stats.innate_skills:
		assert_true(member.skills.is_prepared(skill), skill.display_name)
	assert_eq(member.skills.rank(SaveAssets.skill("numbing_needles")), asebi.skills.rank(SaveAssets.skill("numbing_needles")))
	assert_eq(back.party[0].equipment.weapon, SaveAssets.item("axe"), "bohater ma dalej swoje")
