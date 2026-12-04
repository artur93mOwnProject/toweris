extends TestCase
## Testy wyboru rozmowy NPC (NpcTalk, TalkRule) według flag fabularnych.

var flags := {}
var talk: NpcTalk
var first_time: TalkRule
var reminder: TalkRule


func before_each() -> void:
	flags = {}
	first_time = TalkRule.new()
	first_time.missing_flags = ["quest"]
	first_time.sets_flag = "quest"
	reminder = TalkRule.new()
	reminder.requires_flags = ["quest"]
	talk = NpcTalk.new()
	talk.rules = [first_time, reminder]


func _has_flag(flag: String) -> bool:
	return flags.has(flag)


func test_first_talk_before_quest() -> void:
	assert_eq(talk.pick(_has_flag), first_time)


func test_reminder_after_quest_flag() -> void:
	flags["quest"] = true
	assert_eq(talk.pick(_has_flag), reminder)


func test_rule_needs_all_required_flags() -> void:
	var rule := TalkRule.new()
	rule.requires_flags = ["a", "b"]
	flags["a"] = true
	assert_false(rule.applies(_has_flag))
	flags["b"] = true
	assert_true(rule.applies(_has_flag))


func test_rule_without_conditions_always_applies() -> void:
	assert_true(TalkRule.new().applies(_has_flag))


func test_no_matching_rule_returns_null() -> void:
	var only_after := TalkRule.new()
	only_after.requires_flags = ["done"]
	talk.rules = [only_after]
	assert_eq(talk.pick(_has_flag), null)
