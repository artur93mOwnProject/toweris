extends TestCase
## Strażnik labiryntu: młot na Obronę, oplot, z którego wyrywa partner, i rozbłysk, który przerywają dopiero ciosy obu bohaterów.

const GUARDIAN := preload("res://data/battlers/root_guardian.tres")
const HAMMER := preload("res://data/moves/guardian_hammer.tres")
const GRIP := preload("res://data/moves/guardian_grip.tres")
const FLARE := preload("res://data/moves/guardian_flare.tres")
const FIGHTS := 300
const LEVEL := 7

var rng := RandomNumberGenerator.new()
var hero: Battler
var asebi: Battler
var party: Array[Battler] = []
var boss: Battler


func before_each() -> void:
	rng.seed = 3
	hero = BattleSim.hero_at(LEVEL)
	asebi = TeamSim.ASEBI.recruit(hero)
	party = [hero, asebi]
	boss = Battler.new(GUARDIAN)


func _charge(enemy: Battler, move: EnemyMove) -> void:
	enemy.charge.move = move
	enemy.charge.charging = true
	enemy.charge.struck_by.clear()


## Cios, który na pewno trafił (unik losuje się osobno).
func _hit(by: Battler, target: Battler, skill: Skill = null) -> StrikeResult:
	var result := BattleRules.strike(by, target, skill, rng)
	while result.dodged:
		result = BattleRules.strike(by, target, skill, rng)
	return result


func test_hammer_breaks_on_a_brace() -> void:
	_charge(boss, HAMMER)
	hero.defend()
	assert_true(BattleRules.heavy_strike(boss, hero, rng).broke_stance)
	assert_true(HAMMER.is_answered_by_brace())
	assert_false(GRIP.is_answered_by_brace() or FLARE.is_answered_by_brace(), "tu Obrona nie jest odpowiedzią")


func test_flare_needs_hits_from_two_different_heroes() -> void:
	_charge(boss, FLARE)
	_hit(hero, boss)
	_hit(hero, boss)
	assert_true(boss.is_charging(), "dwa ciosy jednej osoby to za mało")
	assert_true(_hit(asebi, boss).interrupted)
	assert_true(boss.is_broken() and not boss.is_charging())


func test_a_new_charge_forgets_old_hits() -> void:
	_charge(boss, FLARE)
	_hit(hero, boss)
	boss.charge.charging = false
	_charge(boss, FLARE)
	_hit(asebi, boss)
	assert_true(boss.is_charging())


func test_grip_holds_one_until_the_partner_tears_the_roots() -> void:
	assert_true(RootGrip.can_seize(party, hero))
	var grip := RootGrip.new(hero, GRIP)
	assert_true(hero.status.has(StatusSet.Kind.HELD) and not grip.is_over(party))
	assert_eq(TeamRules.free_heroes(party), [asebi] as Array[Battler])
	var before := hero.hp
	assert_eq(grip.squeeze(), GRIP.grip_squeeze)
	assert_eq(hero.hp, before - GRIP.grip_squeeze)
	assert_true(grip.struggle(rng) > 0, "szarpanie nadrywa korzenie")
	while grip.roots.is_alive():
		_hit(asebi, grip.roots)
	assert_true(grip.is_over(party))
	grip.let_go()
	assert_false(hero.status.has(StatusSet.Kind.HELD))


func test_grip_lets_go_when_there_is_no_one_to_help() -> void:
	var grip := RootGrip.new(hero, GRIP)
	asebi.hp = 0
	assert_true(grip.is_over(party))
	grip.let_go()
	assert_false(RootGrip.can_seize(party, hero), "samotnego nie chwyta")


func test_grip_gets_tired() -> void:
	var grip := RootGrip.new(asebi, GRIP)
	for i in GRIP.grip_turns + 1:
		asebi.status.end_turn()
	assert_true(grip.is_over(party))


func test_guardian_never_asks_one_hero_for_what_takes_two() -> void:
	asebi.hp = 0
	boss.charge.switch_to(GUARDIAN.rage.moves)
	var closed := TeamRules.closed_moves(boss, party)
	assert_true(closed.has(GRIP) and closed.has(FLARE) and not closed.has(HAMMER))


func test_second_half_brings_the_flare_and_no_repeats() -> void:
	assert_false(boss.charge.moves().has(FLARE))
	var rule := RageRule.new(boss)
	boss.charge.has_charged = true  # w pierwszej części już coś szykował
	boss.hp = boss.max_hp() / 2
	assert_true(rule.check() and boss.charge.moves().has(FLARE))
	var seen: Array[EnemyMove] = []
	var last: EnemyMove = null
	for i in 60:
		boss.charge.closed = TeamRules.closed_moves(boss, party)
		if boss.charge.next(rng) == Charge.Action.CHARGE:
			assert_ne(boss.charge.move, last, "dwa razy z rzędu to samo")
			last = boss.charge.move
			seen.append(last)
	assert_eq(seen[0], FLARE, "nowy cios zawsze od razu")


func test_fallen_hero_does_not_end_the_fight() -> void:
	hero.hp = 0
	assert_eq(BattleRules.outcome(party, [boss] as Array[Battler]), BattleRules.Outcome.ONGOING)


func test_losing_teaches_only_weaker_parties() -> void:
	assert_true(BossLesson.xp_for(GUARDIAN, 7) > 0)
	assert_eq(BossLesson.xp_for(GUARDIAN, 8), 0)
	var before := hero.xp
	BossLesson.teach(party, 25)
	assert_eq(hero.xp, before + 25)
	assert_eq(asebi.xp, before + 25)


func test_pose_shows_the_intent() -> void:
	var frames := GUARDIAN.battle_frames
	for move: EnemyMove in [HAMMER, GRIP, FLARE]:
		_charge(boss, move)
		assert_eq(MonsterPose.of(boss, false, frames), move.pose)
		assert_true(frames.has_animation(move.pose))
	boss.charge.shatter()
	assert_eq(MonsterPose.of(boss, true, frames), MonsterPose.BROKEN)
	assert_eq(MonsterPose.of(Battler.new(GUARDIAN), true, frames), MonsterPose.RAGE)


## Klikanie Ataku przegrywa, czytanie zamiarów wygrywa w 8–14 rund.
func test_balance_rewards_reading() -> void:
	var sim := TeamSim.new()
	sim.rng.seed = 7
	assert_true(sim.average([GUARDIAN], TeamSim.Style.MASH, LEVEL, FIGHTS).won < 0.15, "samo klikanie")
	assert_true(sim.average([GUARDIAN], TeamSim.Style.BRACE, LEVEL, FIGHTS).won < 0.3, "sama Obrona")
	var smart := sim.average([GUARDIAN], TeamSim.Style.SMART, LEVEL, FIGHTS)
	assert_true(smart.won >= 0.8, "rozsądna gra: %.2f" % smart.won)
	assert_true(smart.rounds >= 8.0 and smart.rounds <= 14.0, "rund: %.1f" % smart.rounds)


func test_texts_are_translated() -> void:
	for key: String in ["NAME_ROOT_GUARDIAN", "NAME_GUARDIAN_ROOTS", "GUARD_CORE_LIT", "GUARD_SEIZED", "GUARD_STRUGGLES", "GUARD_FREED",
			"GUARD_LESSON"]:
		assert_translated(key)
	for move: EnemyMove in [HAMMER, GRIP, FLARE]:
		assert_translated(move.announce)
		assert_translated(move.hint)


## Jest zrośnięty z podłogą: nie dobiega, jego ciosy wyrastają pod celem, a głowa mieści się pod komunikatem.
func test_guardian_strikes_without_running() -> void:
	for look: SkillLook in [GUARDIAN.look, HAMMER.look, GRIP.look]:
		assert_true(look.stays_put() and look.effect != null)
		assert_false(look.is_ranged(), "to nie pocisk")
	var arena := BattleArena.layout(Vector2(400, 300), Vector2(464, 300), Rect2(0, 0, 1600, 1200), Vector2(480, 270))
	var lift := BattleStage.headroom(100.0, arena, Vector2(480, 270))
	for spot in arena.monster_spots + arena.hero_spots:
		assert_true(spot.y - arena.center.y + 135 + lift <= BattleArena.SCREEN_BOTTOM)
	assert_true(lift > 0.0)
	assert_eq(BattlerTag.name_drop(40.0), BattlerTag.NAMES_FROM - 40.0, "nazwa pod komunikatem")
	assert_eq(BattlerTag.name_drop(120.0), 0.0)
	assert_eq(BattleStage.headroom(30.0, arena, Vector2(480, 270)), 0.0, "zwykły potwór nie rusza kamery")
