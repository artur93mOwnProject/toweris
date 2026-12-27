extends TestCase
## Stary Odyniec: szarżę zatrzymuje Obrona, przy połowie HP wpada w szał i wtedy dołącza rywal (BattleGuest).

const BOAR := preload("res://data/battlers/old_boar.tres")
const FIGHTS := 400

var hero: Battler
var boss: Battler
var rule: RageRule
var rng := RandomNumberGenerator.new()


func before_each() -> void:
	hero = BattleSim.hero_at(4)
	boss = Battler.new(BOAR)
	rule = RageRule.new(boss)
	rng.seed = 7


func _rate(style: BattleSim.Style, level: int, care := 1.0) -> float:
	var sim := BattleSim.new()
	sim.rng.seed = 7
	sim.care = care
	return sim.win_rate([BOAR], style, level, FIGHTS)


func test_rage_starts_once_below_half_and_cancels_a_charge() -> void:
	assert_false(rule.check(), "zdrowy")
	assert_false(rule.gores_while_charging())
	boss.charge.charging = true
	boss.hp = boss.max_hp() / 2
	assert_true(rule.check() and not boss.is_charging())
	assert_true(rule.gores_while_charging())
	assert_false(rule.check(), "tylko raz")


func test_one_mighty_blow_does_not_skip_the_rage() -> void:
	boss.take_damage(boss.max_hp() * 2)
	assert_eq(boss.hp, boss.max_hp() / 2)
	assert_true(rule.check())
	boss.take_damage(boss.max_hp())
	assert_false(boss.is_alive(), "w szale już można go pokonać")


## Bez nowych zasad do nauki: Obrona działa tak samo przed szałem i po nim.
func test_defending_breaks_the_charge_before_and_after_the_rage() -> void:
	for raging: bool in [false, true]:
		if raging:
			boss.hp = boss.max_hp() / 2
			rule.check()
		boss.charge.charging = true
		hero.heal_full()
		hero.defend()
		assert_true(BattleRules.heavy_strike(boss, hero, rng).broke_stance, "szał: %s" % raging)
		assert_eq(boss.charge.next(rng), Charge.Action.ATTACK, "wstaje i od razu bije")


func test_rival_cracks_the_guard_and_then_just_strikes() -> void:
	var rival := Battler.newcomer(BOAR.rage.guest.stats)
	assert_true(boss.has_guard_up())
	var skill := BattleGuest.choose_skill(rival, boss)
	assert_true(skill != null and skill.breaks_guard)
	BattleRules.strike(rival, boss, skill, rng)
	assert_false(boss.has_guard_up())
	assert_eq(BattleGuest.choose_skill(rival, boss), null)


func test_guest_scene_and_dialogues_are_ready() -> void:
	var guest := BOAR.rage.guest
	var node := guest.look.instantiate()
	assert_true(node is GuestFighter and guest.intro != null and guest.farewell != null)
	node.free()


## Dostępny na poziomie, z jakim przychodzi się prosto z fabuły (3–5), ale nie dla kogoś, kto tylko klika Atak.
func test_careful_player_wins_on_story_levels() -> void:
	assert_true(_rate(BattleSim.Style.READ_SKILL, 3, 0.8) >= 0.5, "poziom 3")
	assert_true(_rate(BattleSim.Style.READ_SKILL, 4, 0.8) >= 0.75, "poziom 4")
	assert_true(_rate(BattleSim.Style.READ_SKILL, 5, 0.8) >= 0.9, "poziom 5")
	assert_true(_rate(BattleSim.Style.ATTACK, 4) <= 0.3, "sam Atak")


## Projektant (2026-12-26): „praktycznie dzik nie zadał mi żadnego ciosu”. Nawet dobra gra ma kosztować HP.
func test_boar_hurts_even_a_good_player() -> void:
	var sim := BattleSim.new()
	sim.rng.seed = 7
	var share := sim.average_lost([BOAR], BattleSim.Style.READ_SKILL, 4, FIGHTS) / hero.max_hp()
	assert_true(share >= 0.4, "bezbłędny gracz traci %d%% HP" % roundi(share * 100))


func test_only_bosses_rage() -> void:
	for file in ResourceLoader.list_directory("res://data/battlers/"):
		var stats := load("res://data/battlers/" + file) as BattlerStats
		assert_true(stats.rage == null or stats.is_boss, "%s: zwykłe walki mają być szybkie" % file)
