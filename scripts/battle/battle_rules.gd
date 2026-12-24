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
	result.element = skill.element if skill else Element.Kind.NONE
	result.affinity = Element.affinity(target.stats, result.element)
	damage = Element.apply(damage, result.affinity)
	_land(attacker, target, damage, skill, result)
	return result


## Zapowiedziany mocny cios potwora: nie da się go uniknąć ani nie jest krytyczny (gracz wie, co go
## czeka). Przyjęty w osłonie boli mniej i przełamuje atakującego (nie każdy cios na to pozwala);
## trujący zostawia truciznę, w osłonie o połowę słabszą.
static func heavy_strike(attacker: Battler, target: Battler, rng: RandomNumberGenerator) -> StrikeResult:
	var result := StrikeResult.new()
	var move := attacker.charge.move
	var braced := target.is_braced()
	_land(attacker, target, rng.randi_range(move.damage_min, move.damage_max), null, result)
	if move.poison > 0 and target.is_alive():
		var dose := ceili(move.poison / 2.0) if braced else move.poison
		target.status.add(StatusSet.Kind.POISONED, move.poison_turns, dose)
		result.poisoned = true
	if braced and move.breaks_on_brace and target.is_alive():
		attacker.break_stance(target)
		result.broke_stance = true
	return result


## Wspólny koniec ciosu: efekty obu stron, przełamanie celu, Obrona, HP i paski Crux.
static func _land(attacker: Battler, target: Battler, damage: int, skill: Skill, result: StrikeResult) -> void:
	var modifiers := attacker.status.dealt_multiplier() * target.status.taken_multiplier()
	if target.is_broken():
		modifiers *= Charge.BROKEN_MULTIPLIER * (skill.broken_bonus if skill else 1.0)
	damage = maxi(roundi(damage * modifiers), 1)
	result.damage = target.take_damage(DamageRules.mitigate(damage, DamageRules.defense_against(target, result.element)))
	attacker.crux.on_dealt(result.damage, target.max_hp())
	target.crux.on_taken(result.damage, target.max_hp())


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


## Trucizna na końcu tury otrutego; zwraca, ile HP zabrała. Sama nie powala: zostawia 1 HP.
static func poison_tick(battler: Battler) -> int:
	if not battler.is_alive() or not battler.status.acts(StatusSet.Kind.POISONED):
		return 0
	var damage := mini(int(battler.status.value(StatusSet.Kind.POISONED)), battler.hp - 1)
	battler.hp -= damage
	return damage


## Po każdej walce drużyna łapie oddech: SP wraca do pełna (HP nie, to robi karczma albo mikstura).
static func restore_sp(party: Array[Battler]) -> void:
	for member in party:
		member.sp = member.max_sp()


## Stojący (żywi) walczący, w tej samej kolejności.
static func standing(list: Array[Battler]) -> Array[Battler]:
	return list.filter(func(b: Battler) -> bool: return b.is_alive())
