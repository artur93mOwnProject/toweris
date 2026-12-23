extends TestCase
## Testy wyboru rozmowy (Talk, TalkRule) według flag fabularnych i założonego ekwipunku.

var flags := {}
var equipped: Item
var context: TalkContext
var talk: Talk
var first_time: TalkRule
var reminder: TalkRule


func before_each() -> void:
	flags = {}
	equipped = null
	context = TalkContext.new(func(flag: String) -> bool: return flags.has(flag),
			func(item: Item) -> bool: return item == equipped)
	first_time = TalkRule.new()
	first_time.missing_flags = ["quest"]
	first_time.sets_flag = "quest"
	reminder = TalkRule.new()
	reminder.requires_flags = ["quest"]
	talk = Talk.new()
	talk.rules = [first_time, reminder]


func after_each() -> void:
	context = null


func test_first_talk_before_quest() -> void:
	assert_eq(talk.pick(context), first_time)


func test_reminder_after_quest_flag() -> void:
	flags["quest"] = true
	assert_eq(talk.pick(context), reminder)


func test_rule_needs_all_required_flags() -> void:
	var rule := TalkRule.new()
	rule.requires_flags = ["a", "b"]
	flags["a"] = true
	assert_false(rule.applies(context))
	flags["b"] = true
	assert_true(rule.applies(context))


func test_rule_without_conditions_always_applies() -> void:
	assert_true(TalkRule.new().applies(context))


func test_no_matching_rule_returns_null() -> void:
	var only_after := TalkRule.new()
	only_after.requires_flags = ["done"]
	talk.rules = [only_after]
	assert_eq(talk.pick(context), null)


func test_rule_with_required_item_needs_it_equipped() -> void:
	var axe := Item.new()
	var chop := TalkRule.new()
	chop.requires_equipped = axe
	assert_false(chop.applies(context), "bez siekiery nie rąbiemy")
	equipped = axe
	assert_true(chop.applies(context))


func test_falls_back_to_next_rule_without_item() -> void:
	var axe := Item.new()
	var chop := TalkRule.new()
	chop.requires_equipped = axe
	var need_axe := TalkRule.new()
	talk.rules = [chop, need_axe]
	assert_eq(talk.pick(context), need_axe)
	equipped = axe
	assert_eq(talk.pick(context), chop)


func test_apply_gives_takes_items_and_sets_flag() -> void:
	var wood := Item.new()
	var axe := Item.new()
	var inventory := Inventory.new()
	for i in 4:
		inventory.add(wood)
	var flags: Array[String] = []
	var rule := TalkRule.new()
	rule.gives_item = axe
	rule.takes_item = wood
	rule.takes_amount = 3
	rule.sets_flag = "done"
	rule.apply(inventory, Wallet.new(), func(flag: String) -> void: flags.append(flag))
	assert_eq(inventory.count(wood), 1, "zabrano 3 z 4")
	assert_true(inventory.has(axe))
	assert_eq(flags, ["done"] as Array[String])
