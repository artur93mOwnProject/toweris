class_name TeamSim
extends RefCounted
## Walka bohatera i Asebiego bez sceny ze wszystkimi zasadami labiryntu: oplot (RootGrip), ciosy przerywane we dwóch
## (TeamRules), oślepienie, druga część walki z bossem (RageRule), Crux, wspólna technika (DuoStrike) i mikstury.
## Korzystają z niej test_root_guardian.gd, test_labyrinth_monsters.gd i tools/sim_battle.gd. Samo osłabianie wrogów liczy DuoSim.

enum Style {
	MASH,  ## tylko Enter: Atak w pierwszy cel, nic więcej
	SKILLS,  ## umiejętności i Crux, póki starcza SP, ale zamiarów nie czyta
	BRACE,  ## Atak, a na każdą zapowiedź wycelowaną w siebie Obrona; korzeni nie zrywa
	SMART,  ## czyta zamiary, odpowiada na każdy inaczej i osłabia wroga
}

const ASEBI := preload("res://data/companions/asebi.tres")
const MARK := preload("res://data/skills/thorn_mark.tres")
const NUMB := preload("res://data/skills/numbing_needles.tres")
const MAX_ROUNDS := 60  ## bezpiecznik
const DRINK_BELOW := 0.4  ## przy takiej części HP rozsądny gracz sięga po miksturę

var rng := RandomNumberGenerator.new()
var care := 1.0  ## jaką część zapowiedzi zauważa SMART
var knows_duo := false  ## czy bohater umie już wspólną technikę
var potions := 0  ## ile mikstur mają razem
var potion_heal := 15
var gear: Array[Item] = []  ## bohater ma to na sobie oprócz siekiery

var _party: Array[Battler] = []
var _enemies: Array[Battler] = []
var _grip: RootGrip
var _rage: RageRule
var _bottles := 0
var _noticed := {}  # Battler -> czy zauważono jego obecną zapowiedź


## Średnia z `fights` walk od pełnego zdrowia: `won` (0–1), `lost` (stracone HP obu), `rounds`.
func average(monsters: Array, style: Style, level: int, fights: int) -> Dictionary:
	var sum := {won = 0.0, lost = 0.0, rounds = 0.0}
	for i in fights:
		var result := fight(monsters, style, level)
		for key: String in sum:
			sum[key] += float(result[key]) / fights
	return sum


func fight(monsters: Array, style: Style, level: int) -> Dictionary:
	_prepare(monsters, level)
	var full := _party[0].hp + _party[1].hp
	var rounds := 0
	while _goes_on() and rounds < MAX_ROUNDS:
		rounds += 1
		_play_round(style)
	var won := BattleRules.outcome(_party, _enemies) == BattleRules.Outcome.WON
	return {won = int(won), lost = full - _party[0].hp - _party[1].hp, rounds = rounds}


func _prepare(monsters: Array, level: int) -> void:
	var hero := BattleSim.hero_at(level)
	var bag := Inventory.new()
	for item in gear:
		bag.add(item)
		hero.equipment.equip(item, bag)
	if knows_duo:
		hero.learn(DuoStrike.SKILL)
	_party = [hero, ASEBI.recruit(hero)]
	_enemies = []
	for stats: BattlerStats in monsters:
		_enemies.append(Battler.new(stats))
	_rage = RageRule.new(_enemies[0]) if _enemies[0].stats.rage else null
	_grip = null
	_bottles = potions
	_noticed.clear()


func _goes_on() -> bool:
	return BattleRules.outcome(_party, _enemies) == BattleRules.Outcome.ONGOING


func _play_round(style: Style) -> void:
	for battler in TurnOrder.round(_party, _enemies):
		if not battler.is_alive():
			continue
		if battler.status.has(StatusSet.Kind.HELD) and _grip:
			battler.defending = false
			_grip.struggle(rng)
		elif battler.status.has(StatusSet.Kind.SNARED):
			pass  # traci turę
		elif _party.has(battler):
			_hero_turn(battler, style)
		else:
			_enemy_turn(battler)
		if _grip and _grip.held == battler:
			_grip.squeeze()
		BattleRules.poison_tick(battler)
		FireRules.burn_tick(battler)
		battler.status.end_turn()
		if _grip and _grip.is_over(_party):
			_grip.let_go()
			_grip = null
		if not _goes_on():
			return
		if _rage:
			_rage.check()


# --- Potwory ---

func _enemy_turn(enemy: Battler) -> void:
	if enemy.charge:
		enemy.charge.closed = TeamRules.closed_moves(enemy, _party)
	var action := enemy.charge.next(rng) if enemy.charge else Charge.Action.ATTACK
	match action:
		Charge.Action.ATTACK:
			_hit_someone(enemy)
		Charge.Action.CHARGE:
			_noticed[enemy] = care >= 1.0 or rng.randf() < care
			if enemy.charge.move.aims_at_one():
				BattleRules.aim(enemy, _party, rng)
			if _rage and _rage.gores_while_charging():
				_hit_someone(enemy)
		Charge.Action.RELEASE:
			_release(enemy)


func _hit_someone(enemy: Battler) -> void:
	BattleRules.strike(enemy, BattleRules.enemy_target(_party, rng), null, rng)


func _release(enemy: Battler) -> void:
	var move := enemy.charge.move
	if move.is_support():
		BattleRules.rally(enemy, _enemies)
	elif move.hits_all:
		for member in BattleRules.standing(_party):
			BattleRules.heavy_strike(enemy, member, rng)
	else:
		var target := BattleRules.heavy_target(enemy, _party, rng)
		BattleRules.heavy_strike(enemy, target, rng)
		if move.grip and RootGrip.can_seize(_party, target):
			_grip = RootGrip.new(target, move)


# --- Drużyna ---

func _hero_turn(member: Battler, style: Style) -> void:
	member.defending = false
	var target := _pick_target(style)
	match style:
		Style.MASH:
			_strike(member, target, null)
		Style.SKILLS:
			_use_best(member, target)
		Style.BRACE:
			if _charging_at(member) != null:
				member.defend()
			else:
				_strike(member, target, null)
		Style.SMART:
			_play_smart(member, target)


func _play_smart(member: Battler, target: Battler) -> void:
	var threat := _charging_at(member)
	if threat and _noticed.get(threat, false) and threat.charge.move.is_answered_by_brace():
		member.defend()
		return
	if _grip:
		_strike(member, _grip.roots, null)
		return
	if _bottles > 0 and member.hp < member.max_hp() * DRINK_BELOW:
		_bottles -= 1
		member.heal(potion_heal)
		return
	if target.is_charging() and _noticed.get(target, false):
		var move := target.charge.move
		if move.breaks_on_both or move.breaks_on_ranged:
			_answer(member, target, move)
			return
	_use_best(member, target)


## Cios, który przerywa szykowanie: trafić muszą obaj albo ktoś z daleka.
func _answer(member: Battler, target: Battler, move: EnemyMove) -> void:
	var ember := BattleSim.EMBER
	if member == _party[0] and member.can_use(ember) and (move.breaks_on_ranged or target.stats.weak_to.has(ember.element)):
		_strike(member, target, ember)
	else:
		_strike(member, target, null)


func _use_best(member: Battler, target: Battler) -> void:
	if member == _party[0]:
		_hero_best(member, target)
	else:
		_asebi_best(member, target)


func _hero_best(hero: Battler, target: Battler) -> void:
	var enemies: Array[Battler] = [target]
	if knows_duo and hero.can_use(DuoStrike.SKILL) and DuoStrike.missing(DuoStrike.SKILL, _party, enemies) == SkillCheck.Missing.NONE:
		hero.spend_sp(DuoStrike.SKILL)
		DuoStrike.strike(hero, target, DuoStrike.SKILL, _party, rng)
		return
	if hero.crux.is_full():
		_strike(hero, target, hero.stats.crux_skill)
		hero.crux.spend()
		return
	var skill := BattleSim.EMBER if target.stats.weak_to.has(Element.Kind.FIRE) else BattleSim.CLEAVE
	var falls := target.hp <= hero.damage_min() * 0.7
	_strike(hero, target, skill if hero.can_use(skill) and not falls else null)


func _asebi_best(asebi: Battler, target: Battler) -> void:
	var skill: Skill = null
	if target.hp > _party[0].damage_max() * BattleSim.CLEAVE.power:
		if not target.status.has(StatusSet.Kind.MARKED):
			skill = MARK
		elif not target.status.has(StatusSet.Kind.WEAKENED):
			skill = NUMB
	if skill and not asebi.can_use(skill):
		skill = null
	if skill == MARK:
		asebi.spend_sp(MARK)
		SkillAction.apply(asebi, MARK, [target])
	else:
		_strike(asebi, target, skill)


func _strike(member: Battler, target: Battler, skill: Skill) -> void:
	if skill:
		member.spend_sp(skill)
	for i in (skill.hits if skill else 1):
		if target.is_alive():
			BattleRules.strike(member, target, skill, rng)


func _charging_at(member: Battler) -> Battler:
	for enemy in BattleRules.standing(_enemies):
		if enemy.is_charging() and (enemy.charge.target == member or enemy.charge.move.hits_all):
			return enemy
	return null


## Rozsądny gracz najpierw przerywa to, co się da, i dobija przełamanego; reszta bije po kolei.
func _pick_target(style: Style) -> Battler:
	var alive := BattleRules.standing(_enemies)
	if style == Style.SMART:
		for enemy in alive:
			if enemy.is_charging() and _noticed.get(enemy, false) and not enemy.charge.move.is_answered_by_brace() \
					and (enemy.charge.move.breaks_on_both or enemy.charge.move.breaks_on_ranged or enemy.charge.move.breaks_on_damage > 0.0):
				return enemy
		for enemy in alive:
			if enemy.is_broken():
				return enemy
	return alive[0]
