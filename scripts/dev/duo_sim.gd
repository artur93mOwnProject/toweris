class_name DuoSim
extends RefCounted
## Walka bohatera z Asebim rozegrana bez sceny na prawdziwych regułach: czy osłabianie wrogów opłaca się bardziej
## niż samo bicie. Korzystają z niej testy (test_duo_balance.gd) i tools/sim_battle.gd. Bossów z drugą częścią
## walki (BossRage), pancerza i ucieczki tu nie ma; walki jednego bohatera liczy BattleSim.

## Co robi Asebi. Bohater zawsze tnie (Cleave), póki starcza SP; obaj bronią się, gdy cios celuje w nich.
## Osłabiania nie marnuje na wroga, którego bohater zaraz i tak powali.
enum Style {
	BASH,  ## tylko rzuca igłami (zwykły atak)
	MARK,  ## Znak ciernia na celu bohatera, poza tym atak
	NUMB,  ## Drętwe igły w cel bohatera, poza tym atak
	COMBO,  ## najpierw Znak, potem Drętwe igły, poza tym atak
}

const ASEBI := preload("res://data/companions/asebi.tres")
const MARK := preload("res://data/skills/thorn_mark.tres")
const NUMB := preload("res://data/skills/numbing_needles.tres")
const MAX_ROUNDS := 100  ## bezpiecznik

var rng := RandomNumberGenerator.new()


## Średnia z `fights` walk od pełnego zdrowia: `won` (0–1), `lost` (stracone HP obu), `rounds`.
func average(monsters: Array, style: Style, level: int, fights: int) -> Dictionary:
	var sum := {won = 0.0, lost = 0.0, rounds = 0.0}
	for i in fights:
		var result := fight(monsters, style, level)
		for key: String in sum:
			sum[key] += float(result[key]) / fights
	return sum


func fight(monsters: Array, style: Style, level: int) -> Dictionary:
	var hero := BattleSim.hero_at(level)
	var party: Array[Battler] = [hero, ASEBI.recruit(hero)]
	var enemies: Array[Battler] = []
	for stats: BattlerStats in monsters:
		enemies.append(Battler.new(stats))
	var full := party[0].hp + party[1].hp
	var rounds := 0
	while BattleRules.outcome(party, enemies) == BattleRules.Outcome.ONGOING and rounds < MAX_ROUNDS:
		rounds += 1
		_play_round(party, enemies, style)
	var won := BattleRules.outcome(party, enemies) == BattleRules.Outcome.WON
	return {won = int(won), lost = full - party[0].hp - party[1].hp, rounds = rounds}


func _play_round(party: Array[Battler], enemies: Array[Battler], style: Style) -> void:
	for battler in TurnOrder.round(party, enemies):
		if not battler.is_alive():
			continue
		if battler.status.has(StatusSet.Kind.SNARED):
			pass  # traci turę
		elif party.has(battler):
			_hero_turn(battler, party, enemies, style)
		else:
			_enemy_turn(battler, party, enemies)
		BattleRules.poison_tick(battler)
		battler.status.end_turn()
		if BattleRules.outcome(party, enemies) != BattleRules.Outcome.ONGOING:
			return


func _hero_turn(member: Battler, party: Array[Battler], enemies: Array[Battler], style: Style) -> void:
	member.defending = false
	if _is_aimed_at(member, party, enemies):
		member.defend()
		return
	var target := BattleRules.standing(enemies)[0]
	var skill := BattleSim.CLEAVE if member == party[0] else _pick_for_asebi(target, party[0], style)
	if skill and not member.can_use(skill):
		skill = null
	if skill:
		member.spend_sp(skill)
	if skill and not skill.is_attack():
		SkillAction.apply(member, skill, [target])
	else:
		BattleRules.strike(member, target, skill, rng)


static func _is_aimed_at(member: Battler, party: Array[Battler], enemies: Array[Battler]) -> bool:
	return enemies.any(func(enemy: Battler) -> bool: return enemy.is_alive() and enemy.is_charging() \
			and enemy.charge.move.is_answered_by_brace() and BattleRules.threatened(party, [enemy]).has(member))


## `target` to wspólny cel obu (biją po kolei).
static func _pick_for_asebi(target: Battler, hero: Battler, style: Style) -> Skill:
	if _falls_soon(target, hero):
		return null
	if style in [Style.MARK, Style.COMBO] and not target.status.has(StatusSet.Kind.MARKED):
		return MARK
	if style in [Style.NUMB, Style.COMBO] and not target.status.has(StatusSet.Kind.WEAKENED):
		return NUMB
	return null


static func _falls_soon(target: Battler, hero: Battler) -> bool:
	return target.hp <= hero.damage_max() * BattleSim.CLEAVE.power


func _enemy_turn(enemy: Battler, party: Array[Battler], pack: Array[Battler]) -> void:
	var action := enemy.charge.next(rng) if enemy.charge else Charge.Action.ATTACK
	match action:
		Charge.Action.ATTACK:
			BattleRules.strike(enemy, BattleRules.enemy_target(party, rng), null, rng)
		Charge.Action.CHARGE when not enemy.charge.move.is_support():
			BattleRules.aim(enemy, party, rng)
		Charge.Action.RELEASE when enemy.charge.move.is_support():
			BattleRules.rally(enemy, pack)
		Charge.Action.RELEASE:
			BattleRules.heavy_strike(enemy, BattleRules.heavy_target(enemy, party, rng), rng)
