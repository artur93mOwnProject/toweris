extends TestCase
## Test rozmów z mamą w prologu (data/talks/mom.tres): zlecenie drewna, przypomnienie,
## oddanie drewna po pokonaniu King Slime'a (koniec prologu) i rozmowa po prologu.

const MOM := preload("res://data/talks/mom.tres")
const FIREWOOD := preload("res://data/items/firewood.tres")

var _flags: Array[String] = []


func _pick() -> TalkRule:
	var has := func(flag: String) -> bool: return _flags.has(flag)
	var equipped := func(_item: Item) -> bool: return false
	return MOM.pick(TalkContext.new(has, equipped))


func test_first_talk_gives_firewood_quest() -> void:
	assert_eq(_pick().sets_flag, "quest_firewood")


func test_reminder_while_collecting() -> void:
	_flags.append_array(["quest_firewood", "firewood_collected"])
	var rule := _pick()
	assert_true(rule.sets_flag.is_empty(), "przypomnienie nic nie zmienia, póki King Slime żyje")
	assert_true(rule.chapter_end.is_empty())


func test_turning_in_firewood_ends_prologue() -> void:
	_flags.append_array(["quest_firewood", "firewood_collected", "king_slime_defeated"])
	var rule := _pick()
	assert_eq(rule.sets_flag, "prologue_done")
	assert_eq(rule.takes_item, FIREWOOD)
	assert_eq(rule.takes_amount, 3)
	assert_eq(rule.chapter_end, "CHAPTER_END_PROLOGUE")
	assert_translated(rule.chapter_end)


func test_after_prologue_mom_says_something_new() -> void:
	_flags.append_array(["quest_firewood", "firewood_collected", "king_slime_defeated", "prologue_done"])
	var rule := _pick()
	assert_true(rule.sets_flag.is_empty())
	assert_true(rule.chapter_end.is_empty(), "prolog kończy się tylko raz")
