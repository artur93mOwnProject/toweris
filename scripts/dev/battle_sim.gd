class_name BattleSim
extends RefCounted
## Walka rozegrana bez sceny na prawdziwych regułach (BattleRules, Charge, Guard, TurnOrder), żeby liczyć
## balans tysiącami prób. Korzystają z niej testy (test_balance.gd) i tools/sim_battle.gd.
## Kolejność zdarzeń jest taka jak w Battle; ucieczki, przedmiotów i umiejętności bez ciosu tu nie ma.

## Jak gra gracz. Wszyscy od razu używają pełnego paska Crux i tną pancerz, gdy znają cięcie.
enum Style {
	ATTACK,  ## tylko Atak
	SPAM,  ## `main_skill`, póki starcza SP; zamiarów nie czyta
	READ,  ## Atak, a przed mocnym ciosem Obrona
	READ_SKILL,  ## `main_skill`, a przed mocnym ciosem Obrona
}

const HERO := preload("res://data/battlers/hero.tres")
const AXE := preload("res://data/items/axe.tres")
const EMBER := preload("res://data/skills/ember_slash.tres")
const CLEAVE := preload("res://data/skills/cleave.tres")
const MAX_ROUNDS := 200  ## bezpiecznik: dłuższa walka liczy się jako przegrana

var rng := RandomNumberGenerator.new()
var _sparks: SparkField  # iskry w walce z bossem, inaczej null
var care := 1.0  ## jaką część zapowiedzi zauważa gracz, który czyta zamiary (1 = nie myli się nigdy)
var uses_sparks := false  ## gracz odpowiada na szarżę korzeniem i parzy pancerz (tylko bossowie z areną)
var main_skill: Skill = CLEAVE  ## cios stylów SPAM i READ_SKILL; bohater musi go znać


## Bohater `level` poziomu z siekierą, w pełni zdrowy; `knows_cleave` = zna już cięcie.
static func hero_at(level: int, knows_cleave := true) -> Battler:
	var hero := Battler.newcomer(HERO)
	var bag := Inventory.new()
	bag.add(AXE)
	hero.equipment.equip(AXE, bag)
	if level > 1:
		hero.gain_xp(Battler.xp_for_level(level))
	if knows_cleave:
		hero.learn(CLEAVE)
	return hero


## Część wygranych (0–1) z `fights` walk, każda od pełnego zdrowia.
func win_rate(monsters: Array, style: Style, level: int, fights: int, knows_cleave := true) -> float:
	var wins := 0
	for i in fights:
		if fight(hero_at(level, knows_cleave), monsters, style).won:
			wins += 1
	return float(wins) / fights


## Średnio stracone HP w jednej walce od pełnego zdrowia.
func average_lost(monsters: Array, style: Style, level: int, fights: int, knows_cleave := true) -> float:
	var lost := 0
	for i in fights:
		lost += fight(hero_at(level, knows_cleave), monsters, style).lost
	return float(lost) / fights


## Jedna walka; `hero` zostaje ze stanem po niej (HP, a po wygranej też PD i SP jak w Battle).
## Zwraca `won`, `lost` (stracone HP) i `rounds`.
func fight(hero: Battler, monsters: Array, style: Style) -> Dictionary:
	if hero.skills.known.has(CLEAVE):
		hero.learn(main_skill)
	hero.crux.reset()
	hero.status.clear()
	hero.defending = false
	var party: Array[Battler] = [hero]
	var enemies: Array[Battler] = []
	for stats: BattlerStats in monsters:
		enemies.append(Battler.new(stats))
	_sparks = SparkField.new(enemies[0]) if enemies[0].stats.arena else null
	hero.spark_bonus = _sparks.hero_bonus() if _sparks else 0.0
	var hp_before := hero.hp
	var rounds := 0
	while BattleRules.outcome(party, enemies) == BattleRules.Outcome.ONGOING and rounds < MAX_ROUNDS:
		rounds += 1
		_play_round(hero, party, enemies, style)
	var won := BattleRules.outcome(party, enemies) == BattleRules.Outcome.WON
	var lost := hp_before - hero.hp
	hero.spark_bonus = 0.0
	if won:
		hero.gain_xp(BattleRules.xp_reward(enemies))
	BattleRules.restore_sp(party)
	return {won = won, lost = lost, rounds = rounds}


func _play_round(hero: Battler, party: Array[Battler], enemies: Array[Battler], style: Style) -> void:
	if _sparks:
		_sparks.start_round()
	for enemy in enemies:
		if enemy.is_alive() and enemy.guard:
			enemy.guard.tick()
	for battler in TurnOrder.round(party, enemies):
		if not battler.is_alive():
			continue
		if battler.status.has(StatusSet.Kind.SNARED):
			pass  # traci turę
		elif battler == hero:
			_hero_turn(hero, party, enemies, style)
		else:
			_enemy_turn(battler, hero, party, enemies)
		BattleRules.poison_tick(battler)
		FireRules.burn_tick(battler)
		if _sparks and battler == enemies[0]:
			_sparks.burn(hero, battler)
		battler.status.end_turn()
		if BattleRules.outcome(party, enemies) != BattleRules.Outcome.ONGOING:
			return
		if _sparks:
			_sparks.enrage(enemies[0])


func _hero_turn(hero: Battler, party: Array[Battler], enemies: Array[Battler], style: Style) -> void:
	hero.defending = false
	var alive := BattleRules.standing(enemies)
	var target := _pick_target(alive, style)
	var skill := _pick_skill(hero, target, style)
	var notices := _reads(style) and _notices()
	if _sparks:
		_place_spark(hero, target, notices)
		if _sparks.count(SparkField.Place.ROOT) > 0 and target.is_charging():
			notices = false  # szarżę zatrzyma korzeń, można bić
	var raging_charge := _sparks != null and _sparks.raging and target.is_charging() and target.hp > _sure_damage(hero, target, skill)
	if notices and (raging_charge or _should_brace(hero, alive, target, skill)):  # w szale Obrona tylko łagodzi cios
		hero.defend()
		return
	if hero.crux.is_full():
		_strike(hero, target, hero.stats.crux_skill, party)
		hero.crux.spend()
		return
	if skill:
		hero.spend_sp(skill)
	_strike(hero, target, skill, party)


## Rozsądny gracz: przed szarżą iskra na korzeń, przy całym pancerzu na bossa, a poza tym przy sobie.
func _place_spark(hero: Battler, boss: Battler, notices: bool) -> void:
	_sparks.start_turn()
	if uses_sparks and notices:
		if boss.is_charging() and _sparks.count(SparkField.Place.ROOT) == 0:
			_sparks.move_to(SparkField.Place.ROOT)
		elif boss.has_guard_up():
			_sparks.move_to(SparkField.Place.FOE)
		elif not boss.is_charging():
			_sparks.move_to(SparkField.Place.HERO)
	hero.spark_bonus = _sparks.hero_bonus()


func _notices() -> bool:
	return care >= 1.0 or rng.randf() < care


static func _reads(style: Style) -> bool:
	return style == Style.READ or style == Style.READ_SKILL


## Kto czyta zamiary, najpierw dobija przełamanego (dostaje więcej obrażeń); reszta bije po kolei.
static func _pick_target(alive: Array[Battler], style: Style) -> Battler:
	if _reads(style):
		for enemy in alive:
			if enemy.is_broken():
				return enemy
		for enemy in alive:  # szykowanie, które da się przerwać tylko ciosem
			if enemy.is_charging() and not enemy.charge.move.is_answered_by_brace():
				return enemy
	return alive[0]


## Cleave na pancerz zawsze, `main_skill` na resztę tylko w stylach z umiejętnością; null = Atak.
func _pick_skill(hero: Battler, target: Battler, style: Style) -> Skill:
	if target.has_guard_up():
		return CLEAVE if _can_use(hero, CLEAVE) else null
	if style in [Style.SPAM, Style.READ_SKILL] and _can_use(hero, main_skill):
		return main_skill
	return null


static func _can_use(hero: Battler, skill: Skill) -> bool:
	return hero.skills.known.has(skill) and hero.can_use(skill)


## Obrona ma sens przed ciosem, który osłona przełamuje, chyba że bohater właśnie dobija ostatniego.
static func _should_brace(hero: Battler, alive: Array[Battler], target: Battler, skill: Skill) -> bool:
	if not alive.any(func(e: Battler) -> bool: return e.is_charging() and e.charge.move.is_answered_by_brace()):
		return false
	if skill and target.is_charging() and alive.size() == 1 and not target.has_guard_up() \
			and Element.affinity(target.stats, skill.element) == Element.Affinity.WEAK:
		return false  # cios w słabość sam przerywa szykowanie
	return alive.size() > 1 or target.hp > _sure_damage(hero, target, skill)


## Najmniejsze obrażenia ciosu bez krytyka (tyle bohater może być pewny).
static func _sure_damage(hero: Battler, target: Battler, skill: Skill) -> int:
	if target.guard and target.guard.blocks(skill):
		return 0
	var damage := hero.damage_min()
	if skill:
		damage = roundi(damage * hero.skills.power_of(skill) * DamageRules.power_multiplier(hero.power()))
	return DamageRules.mitigate(damage, DamageRules.defense_against(target, skill.element if skill else Element.Kind.NONE))


## Cios bohatera; odbity od pancerza może nauczyć cięcia jak w grze.
func _strike(hero: Battler, target: Battler, skill: Skill, party: Array[Battler]) -> void:
	for i in (skill.hits if skill else 1):
		if target.is_alive() and BattleRules.strike(hero, target, skill, rng).blocked:
			_learn(hero, target, party)


func _enemy_turn(enemy: Battler, hero: Battler, party: Array[Battler], pack: Array[Battler]) -> void:
	var action := enemy.charge.next(rng) if enemy.charge else Charge.Action.ATTACK
	if _sparks and action == Charge.Action.RELEASE and _sparks.trip(hero, enemy):
		return
	match action:
		Charge.Action.ATTACK:
			BattleRules.strike(enemy, hero, null, rng)
		Charge.Action.RELEASE when enemy.charge.move.rally > 0.0:
			BattleRules.rally(enemy, pack)
		Charge.Action.RELEASE:
			if BattleRules.heavy_strike(enemy, hero, rng).broke_stance:
				_learn(hero, enemy, party)


func _learn(hero: Battler, enemy: Battler, party: Array[Battler]) -> void:
	var lesson := BattleRules.guard_lesson(hero, enemy, party)
	if lesson:
		hero.learn(lesson)
