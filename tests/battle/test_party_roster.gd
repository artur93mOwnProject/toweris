extends TestCase
## Kto dołącza do drużyny: flaga towarzysza dodaje go raz, z doświadczeniem bohatera i we własnym ekwipunku.

const HERO := preload("res://data/battlers/hero.tres")
const ASEBI := preload("res://data/companions/asebi.tres")
const COMPANIONS: Array[Companion] = [ASEBI]

var party: Array[Battler] = []
var flags := {}


func before_each() -> void:
	party = [Battler.newcomer(HERO)]
	flags = {}


func _gather() -> Array[Battler]:
	return PartyRoster.gather(party, COMPANIONS, func(flag: String) -> bool: return flags.has(flag))


func test_nobody_joins_without_the_flag() -> void:
	assert_true(_gather().is_empty())
	assert_eq(party.size(), 1)


func test_flag_brings_the_companion_exactly_once() -> void:
	party[0].gain_xp(100)
	flags["asebi_joined"] = true
	assert_eq(_gather().size(), 1)
	assert_eq(party.size(), 2)
	assert_eq(party[1].level, party[0].level, "ten sam poziom")
	assert_eq(party[1].hp, party[1].max_hp())
	assert_eq(party[1].equipment.weapon, SaveAssets.item("needles"))
	assert_true(_gather().is_empty(), "drugi raz nikt nie dochodzi")
	assert_eq(party.size(), 2)


func test_empty_party_waits_for_the_hero() -> void:
	party.clear()
	flags["asebi_joined"] = true
	_gather()
	assert_true(party.is_empty(), "drużynę zaczyna bohater z mapy")


func test_full_party_takes_nobody() -> void:
	while party.size() < Battle.MAX_PARTY:
		party.append(Battler.newcomer(HERO))
	flags["asebi_joined"] = true
	_gather()
	assert_eq(party.size(), Battle.MAX_PARTY)


func test_talk_rule_flag_is_enough() -> void:
	var rule := TalkRule.new()
	rule.sets_flag = ASEBI.join_flag
	rule.apply(Inventory.new(), Wallet.new(), func(flag: String) -> void:
		flags[flag] = true
		_gather())
	assert_eq(party.size(), 2)


func test_only_the_list_of_pairs_brings_asebi() -> void:
	var bringing: Array[String] = []
	for file in ResourceLoader.list_directory("res://data/talks/"):
		if file.ends_with(".tres"):
			for rule in (load("res://data/talks/" + file) as Talk).rules:
				if rule.sets_flag == ASEBI.join_flag:
					bringing.append(file)
	assert_eq(bringing, ["wakaba_notice.tres"] as Array[String])
