extends TestCase
## Balans na prawdziwych regułach: kto ignoruje zamiary, z królem zwykle przegrywa, kto się przed
## mocnym ciosem broni, wygrywa. Ziarno stałe, więc wynik jest powtarzalny.

const HERO := preload("res://data/battlers/hero.tres")
const AXE := preload("res://data/items/axe.tres")
const CLEAVE := preload("res://data/skills/cleave.tres")
const KING := preload("res://data/battlers/king_slime.tres")
const SLIME := preload("res://data/battlers/slime.tres")
const BOAR := preload("res://data/battlers/boar.tres")
const MUSHROOM := preload("res://data/battlers/mushroom.tres")
const FIGHTS := 1000

var rng := RandomNumberGenerator.new()


func before_each() -> void:
	rng.seed = 7


func test_king_punishes_ignoring_intents() -> void:
	var rate := _win_rate([KING], false)
	assert_true(rate <= 0.3, "klikanie wygrywa %d%%" % roundi(rate * 100))


func test_king_is_beatable_by_reading_intents() -> void:
	var rate := _win_rate([KING], true)
	assert_true(rate >= 0.9, "czytanie wygrywa %d%%" % roundi(rate * 100))


func test_single_random_fights_are_not_deadly_at_full_hp() -> void:
	for stats: BattlerStats in [SLIME, MUSHROOM, BOAR]:
		assert_true(_win_rate([stats], false) >= 0.99, stats.display_name)


func test_reading_intents_saves_hp_in_common_fights() -> void:
	for group: Array in [[SLIME], [SLIME, SLIME], [BOAR]]:  # grzybka się nie przeczekuje, tylko dobija
		var mash := _average_lost(group, false)
		var read := _average_lost(group, true)
		assert_true(read <= mash * 0.85, "%s x%d: klikanie %.1f, czytanie %.1f" % [group[0].display_name, group.size(), mash, read])


func _average_lost(monsters: Array, reads: bool) -> float:
	rng.seed = 7
	var lost := 0
	for i in FIGHTS:
		lost += _fight(monsters, reads).lost
	return float(lost) / FIGHTS


## Część wygranych walk bohatera 2. poziomu z siekierą. `reads` = broni się, gdy ktoś szykuje cios (chyba że właśnie dobije ostatniego).
func _win_rate(monsters: Array, reads: bool) -> float:
	var wins := 0
	for i in FIGHTS:
		if _fight(monsters, reads).won:
			wins += 1
	return float(wins) / FIGHTS


## Jedna walka: `won`, `lost` (stracone HP) i `releases` (ile mocnych ciosów spadło).
func _fight(monsters: Array, reads: bool, level := 2) -> Dictionary:
	var hero := Battler.new(HERO)
	var bag := Inventory.new()
	bag.add(AXE)
	hero.equipment.equip(AXE, bag)
	if level > 1:
		hero.gain_xp(Battler.xp_for_level(level))
	var party: Array[Battler] = [hero]
	var enemies: Array[Battler] = []
	for stats: BattlerStats in monsters:
		enemies.append(Battler.new(stats))
	var releases := 0
	while BattleRules.outcome(party, enemies) == BattleRules.Outcome.ONGOING:
		for enemy in enemies:
			if enemy.guard:
				enemy.guard.tick()
		for battler in TurnOrder.round(party, enemies):
			if not battler.is_alive() or not hero.is_alive():
				continue
			if battler == hero:
				_hero_turn(hero, enemies, reads)
			else:
				releases += 1 if _enemy_turn(battler, hero) else 0
			BattleRules.poison_tick(battler)
			battler.status.end_turn()
	return {
		won = BattleRules.outcome(party, enemies) == BattleRules.Outcome.WON,
		lost = hero.max_hp() - hero.hp,
		releases = releases,
	}


func _hero_turn(hero: Battler, enemies: Array[Battler], reads: bool) -> void:
	hero.defending = false
	var alive := BattleRules.standing(enemies)
	var finishes: bool = alive.size() == 1 and alive[0].hp <= DamageRules.mitigate(hero.damage_min(), alive[0].defense())
	if reads and not finishes and alive.any(func(e: Battler) -> bool: return e.is_charging() and e.charge.move.breaks_on_brace):
		hero.defend()
		return
	var target: Battler = alive[0]
	if hero.crux.is_full():  # oba style gry używają pełnego paska od razu
		BattleRules.strike(hero, target, hero.stats.crux_skill, rng)
		hero.crux.spend()
		return
	var skill: Skill = CLEAVE if target.has_guard_up() and hero.sp >= CLEAVE.sp_cost else null
	if skill:
		hero.spend_sp(skill)
	BattleRules.strike(hero, target, skill, rng)


## Zwraca, czy spadł mocny cios.
func _enemy_turn(enemy: Battler, hero: Battler) -> bool:
	match enemy.charge.next(rng):
		Charge.Action.ATTACK:
			BattleRules.strike(enemy, hero, null, rng)
		Charge.Action.RELEASE:
			BattleRules.heavy_strike(enemy, hero, rng)
			return true
	return false
