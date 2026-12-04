extends TestCase
## Testy pancerza (Guard) i danych King Slime'a: odbijanie zwykłych ciosów, rozbijanie cięciem,
## odrastanie po kilku rundach i lekcja cięcia w pierwszej walce.

const CLEAVE := preload("res://data/skills/cleave.tres")
const KING := preload("res://data/battlers/king_slime.tres")
const SLIME := preload("res://data/battlers/slime.tres")

var guard: Guard


func before_each() -> void:
	guard = Guard.new(3)


func test_intact_guard_blocks_plain_attack() -> void:
	assert_true(guard.is_up())
	assert_true(guard.blocks(null))
	assert_false(guard.breaks(null))


func test_breaking_skill_shatters_guard() -> void:
	assert_false(guard.blocks(CLEAVE), "cięcie przechodzi")
	assert_true(guard.breaks(CLEAVE))
	guard.shatter()
	assert_false(guard.is_up())
	assert_false(guard.blocks(null), "rozbity pancerz nie blokuje")
	assert_false(guard.breaks(CLEAVE), "rozbitego nie rozbija się drugi raz")


func test_guard_regrows_after_turns() -> void:
	guard.shatter()
	assert_false(guard.tick(), "1. runda")
	assert_false(guard.tick(), "2. runda")
	assert_true(guard.tick(), "3. runda: odrasta")
	assert_true(guard.is_up())
	assert_false(guard.tick(), "cały pancerz nic nie zmienia")


func test_king_slime_has_guard_and_teaches_cleave() -> void:
	var king := Battler.new(KING)
	assert_true(king.has_guard_up())
	assert_eq(KING.guard_lesson, CLEAVE)
	assert_true(KING.guard_lesson_dialogue != null and not KING.guard_lesson_dialogue.is_empty())
	assert_false(Battler.new(SLIME).has_guard_up(), "zwykły slime bez pancerza")


func test_knows_guard_breaker_after_learning_cleave() -> void:
	var hero := Battler.new(SLIME)
	assert_false(hero.knows_guard_breaker())
	hero.learn(CLEAVE)
	assert_true(hero.knows_guard_breaker())


func test_guard_texts_are_translated() -> void:
	for key in ["BATTLE_GUARD_TAG", "BATTLE_GUARD_BLOCK", "BATTLE_GUARD_BROKEN", "BATTLE_GUARD_RESTORED", "BATTLE_LEARNED"]:
		assert_translated(key)
