class_name BattleRules
extends RefCounted
## Reguły walki bez sceny (do testów): kiedy walka się kończy, kogo atakuje potwór (cel bohatera wybiera
## gracz w TargetPicker), ile PD i złota za zwycięstwo i kto dostaje PD. Battle tylko o nie pyta i pokazuje wynik;
## kolejność ruchów w rundzie jest w TurnOrder, ucieczka w FleeRule, obrażenia w Battler, pancerz w Guard.

enum Outcome { ONGOING, WON, LOST }


## Czy walka trwa, czy któraś strona już leży.
static func outcome(party: Array[Battler], enemies: Array[Battler]) -> Outcome:
	if standing(enemies).is_empty():
		return Outcome.WON
	if standing(party).is_empty():
		return Outcome.LOST
	return Outcome.ONGOING


## Cel ciosu potwora: losowy stojący bohater. null = nikt nie stoi.
static func enemy_target(party: Array[Battler], rng: RandomNumberGenerator) -> Battler:
	var alive := standing(party)
	return alive[rng.randi() % alive.size()] if not alive.is_empty() else null


## Cios `attacker` w `target` (`skill` = null to zwykły atak): pancerz go odbija albo cios go rozbija,
## cel może zrobić unik (Szczęście), potem obrażenia: krytyk, słabość lub odporność na żywioł, Obrona
## celu (DamageRules), postawa obronna (cel traci HP). Koszt SP płaci się wcześniej, przy wyborze ciosu.
static func strike(attacker: Battler, target: Battler, skill: Skill, rng: RandomNumberGenerator) -> StrikeResult:
	var result := StrikeResult.new()
	if target.guard and target.guard.blocks(skill):
		result.blocked = true
		return result
	if target.guard and target.guard.breaks(skill):
		target.guard.shatter()
		result.broke_guard = true
	if not _sure_hit(attacker, skill) and DamageRules.happens(DamageRules.dodge_chance(target.luck()), rng):
		result.dodged = true
		return result
	var damage := attacker.roll_damage(skill, rng)
	if skill and skill.hits > 1:
		damage = maxi(roundi(float(damage) / skill.hits), 1)
	if DamageRules.happens(DamageRules.crit_chance(attacker.luck()), rng):
		result.critical = true
		damage = DamageRules.critical(damage)
	result.affinity = Element.affinity(target.stats, skill.element if skill else Element.Kind.NONE)
	damage = Element.apply(damage, result.affinity)
	var modifiers := attacker.status.dealt_multiplier() * target.status.taken_multiplier()
	damage = maxi(roundi(damage * modifiers), 1)
	result.damage = target.take_damage(DamageRules.mitigate(damage, DamageRules.defense_against(target, skill)))
	attacker.crux.on_dealt(result.damage, target.max_hp())
	target.crux.on_taken(result.damage, target.max_hp())
	return result


## Cios Crux zawsze trafia (nie da się przed nim zrobić uniku).
static func _sure_hit(attacker: Battler, skill: Skill) -> bool:
	return skill != null and skill == attacker.stats.crux_skill


## Czego bohater uczy się, gdy jego cios odbił się od pancerza `target` (null = niczego): ciosu
## rozbijającego pancerz, jeśli potwór ma taką lekcję, a bohater jeszcze takiego ciosu nie zna.
static func guard_lesson(attacker: Battler, target: Battler, party: Array[Battler]) -> Skill:
	var lesson := target.stats.guard_lesson
	if lesson and party.has(attacker) and not attacker.knows_guard_breaker() and attacker.can_learn(lesson):
		return lesson
	return null


## PD za wygraną: suma nagród wszystkich potworów z walki.
static func xp_reward(enemies: Array[Battler]) -> int:
	var xp := 0
	for enemy in enemies:
		xp += enemy.stats.xp_reward
	return xp


## Złoto za wygraną: suma nagród wszystkich potworów z walki (trafia do wspólnego portfela).
static func gold_reward(enemies: Array[Battler]) -> int:
	var gold := 0
	for enemy in enemies:
		gold += enemy.stats.gold_reward
	return gold


## Kto dostaje PD: tylko bohaterowie, którzy dotrwali do końca walki (jak w FF).
static func rewarded(party: Array[Battler]) -> Array[Battler]:
	return standing(party)


## Stojący (żywi) walczący, w tej samej kolejności.
static func standing(list: Array[Battler]) -> Array[Battler]:
	return list.filter(func(b: Battler) -> bool: return b.is_alive())
