class_name BattleSim
extends RefCounted
## Walka rozegrana bez sceny na prawdziwych regułach (BattleRules, Charge, Guard, TurnOrder), żeby liczyć
## balans tysiącami prób. Korzystają z niej testy (test_balance.gd) i tools/sim_battle.gd.
## Kolejność zdarzeń jest taka jak w Battle; ucieczki, przedmiotów i umiejętności bez ciosu (poza sidłami w stylu ALWAYS_SNARE) tu nie ma.

## Jak gra gracz. Wszyscy od razu używają pełnego paska Crux i tną pancerz, gdy znają cięcie.
enum Style {
	ATTACK,  ## tylko Atak
	SPAM,  ## `main_skill`, póki starcza SP; zamiarów nie czyta
	READ,  ## Atak, a przed mocnym ciosem Obrona
	READ_SKILL,  ## `main_skill`, a przed mocnym ciosem Obrona
	SAVE_SKILL,  ## Atak, a `main_skill` dopiero na szykowanie, które przerywa mocny cios (EnemyMove.breaks_on_damage)
	ALWAYS_BRACE,  ## Atak, a na każdą zapowiedź Obrona, nawet gdy nic nie da
	ALWAYS_STRONG,  ## Atak, a na każdą zapowiedź `main_skill`; nigdy się nie broni
	ALWAYS_SNARE,  ## Atak, a na każdą zapowiedź sidła, póki starcza SP, potem Obrona
}

const HERO := preload("res://data/battlers/hero.tres")
const AXE := preload("res://data/items/axe.tres")
const EMBER := preload("res://data/skills/ember_slash.tres")
const SNARE := preload("res://data/skills/snare.tres")
const CLEAVE := preload("res://data/skills/cleave.tres")
const MAX_ROUNDS := 200  ## bezpiecznik: dłuższa walka liczy się jako przegrana

var rng := RandomNumberGenerator.new()
var _rage: RageRule  # druga część walki z bossem, inaczej null
var _guests: Array[Battler] = []  # kto dołączył, gdy boss wpadł w szał
var care := 1.0  ## jaką część zapowiedzi zauważa gracz, który czyta zamiary (1 = nie myli się nigdy)
var gear: Array[Item] = []  ## w win_rate bohater ma to na sobie oprócz siekiery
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
		var hero := hero_at(level, knows_cleave)
		_dress(hero)
		if fight(hero, monsters, style).won:
			wins += 1
	return float(wins) / fights


func _dress(hero: Battler) -> void:
	var bag := Inventory.new()
	for item in gear:
		bag.add(item)
		hero.equipment.equip(item, bag)


## Średnio stracone HP w jednej walce od pełnego zdrowia.
func average_lost(monsters: Array, style: Style, level: int, fights: int, knows_cleave := true) -> float:
	var lost := 0
	for i in fights:
		lost += fight(hero_at(level, knows_cleave), monsters, style).lost
	return float(lost) / fights


## Jedna walka; `hero` zostaje ze stanem po niej (HP, a po wygranej też PD i SP jak w Battle).
## Zwraca `won`, `lost` (stracone HP), `rounds` i `raged` (boss wpadł w szał).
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
	_rage = RageRule.new(enemies[0]) if enemies[0].stats.rage else null
	_guests.clear()
	var hp_before := hero.hp
	var rounds := 0
	while BattleRules.outcome(party, enemies) == BattleRules.Outcome.ONGOING and rounds < MAX_ROUNDS:
		rounds += 1
		_play_round(hero, party, enemies, style)
	var won := BattleRules.outcome(party, enemies) == BattleRules.Outcome.WON
	var lost := hp_before - hero.hp
	if won:
		hero.gain_xp(BattleRules.xp_reward(enemies))
	BattleRules.restore_sp(party)
	return {won = won, lost = lost, rounds = rounds, raged = _rage != null and _rage.raging}


func _play_round(hero: Battler, party: Array[Battler], enemies: Array[Battler], style: Style) -> void:
	for enemy in enemies:
		if enemy.is_alive() and enemy.guard:
			enemy.guard.tick()
	for battler in TurnOrder.round(_side(party), enemies):
		if not battler.is_alive():
			continue
		if battler.status.has(StatusSet.Kind.SNARED):
			pass  # traci turę
		elif battler == hero:
			_hero_turn(hero, party, enemies, style)
		elif _guests.has(battler):
			_guest_turn(battler, enemies)
		else:
			_enemy_turn(battler, hero, party, enemies)
		BattleRules.poison_tick(battler)
		FireRules.burn_tick(battler)
		battler.status.end_turn()
		if BattleRules.outcome(party, enemies) != BattleRules.Outcome.ONGOING:
			return
		if _rage and _rage.check() and _rage.rage.guest:
			_guests.append(Battler.newcomer(_rage.rage.guest.stats))
			_guest_turn(_guests[0], enemies)


## Drużyna i ten, kto dołączył, w kolejności jak w Battle.
func _side(party: Array[Battler]) -> Array[Battler]:
	var side: Array[Battler] = []
	side.append_array(party)
	side.append_array(_guests)
	return side


func _guest_turn(guest: Battler, enemies: Array[Battler]) -> void:
	var foe := BattleRules.standing(enemies)[0]
	BattleRules.strike(guest, foe, BattleGuest.choose_skill(guest, foe), rng)


func _hero_turn(hero: Battler, party: Array[Battler], enemies: Array[Battler], style: Style) -> void:
	hero.defending = false
	var alive := BattleRules.standing(enemies)
	var target := _pick_target(alive, style)
	var notices := _reads(style) and _notices()
	var skill := _pick_skill(hero, target, style, notices)
	if style == Style.ALWAYS_SNARE and target.is_charging() and hero.sp >= SNARE.sp_cost:
		hero.spend_sp(SNARE)
		SkillAction.apply(hero, SNARE, [target])
		return
	if style in [Style.ALWAYS_BRACE, Style.ALWAYS_SNARE] and target.is_charging() or notices and _should_brace(hero, alive, target, skill):
		hero.defend()
		return
	if notices and style in [Style.READ, Style.READ_SKILL] and _braces_for_want_of_better(hero, target, skill):
		hero.defend()
		return
	if hero.crux.is_full():
		_strike(hero, target, hero.stats.crux_skill, party)
		hero.crux.spend()
		return
	if skill:
		hero.spend_sp(skill)
	_strike(hero, target, skill, party)


func _notices() -> bool:
	return care >= 1.0 or rng.randf() < care


static func _reads(style: Style) -> bool:
	return style in [Style.READ, Style.READ_SKILL, Style.SAVE_SKILL]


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
## `notices`: gracz zauważył zapowiedź.
func _pick_skill(hero: Battler, target: Battler, style: Style, notices := true) -> Skill:
	if target.has_guard_up():
		return CLEAVE if _can_use(hero, CLEAVE) else null
	var interrupts := style == Style.SAVE_SKILL and notices and target.is_charging() and not target.charge.move.is_answered_by_brace() \
			or style == Style.ALWAYS_STRONG and target.is_charging()
	if (interrupts or style in [Style.SPAM, Style.READ_SKILL]) and _can_use(hero, main_skill):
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


## Szykowany cios przerywa tylko mocne trafienie, a bohater nie ma teraz takiego (np. brakło SP): zostaje Obrona.
static func _braces_for_want_of_better(hero: Battler, target: Battler, skill: Skill) -> bool:
	if not target.is_charging() or hero.crux.is_full():
		return false
	var move := target.charge.move
	if move.is_answered_by_brace() or move.pierces_brace or move.is_support() or move.breaks_on_damage <= 0.0:
		return false
	var damage := _sure_damage(hero, target, skill)
	return damage < move.breaks_on_damage * target.max_hp() and damage < target.hp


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
	match action:
		Charge.Action.ATTACK:
			BattleRules.strike(enemy, hero, null, rng)
		Charge.Action.CHARGE when _rage and _rage.gores_while_charging():
			BattleRules.strike(enemy, hero, null, rng)
		Charge.Action.RELEASE when enemy.charge.move.is_support():
			BattleRules.rally(enemy, pack)
		Charge.Action.RELEASE:
			if BattleRules.heavy_strike(enemy, hero, rng).broke_stance:
				_learn(hero, enemy, party)


func _learn(hero: Battler, enemy: Battler, party: Array[Battler]) -> void:
	var lesson := BattleRules.guard_lesson(hero, enemy, party)
	if lesson:
		hero.learn(lesson)
