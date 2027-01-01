class_name BattleRules
extends RefCounted
## Reguły walki bez sceny (do testów): kiedy walka się kończy, kogo atakuje potwór (cel bohatera wybiera
## gracz w TargetPicker), ile PD i złota za zwycięstwo i kto dostaje PD. Battle tylko o nie pyta i pokazuje wynik;
## kolejność ruchów w rundzie jest w TurnOrder, ucieczka w FleeRule, obrażenia w Battler, pancerz w Guard.

enum Outcome { ONGOING, WON, LOST }

const BLIND_MISS := 0.5  ## tak często pudłuje oślepiony


## Czy walka trwa, czy któraś strona już leży. Gdy ogień powali obie naraz, to przegrana: nie ma kto iść dalej.
static func outcome(party: Array[Battler], enemies: Array[Battler]) -> Outcome:
	if standing(party).is_empty():
		return Outcome.LOST
	if standing(enemies).is_empty():
		return Outcome.WON
	return Outcome.ONGOING


## Cel ciosu potwora: losowy stojący bohater. null = nikt nie stoi.
static func enemy_target(party: Array[Battler], rng: RandomNumberGenerator) -> Battler:
	var alive := standing(party)
	return alive[rng.randi() % alive.size()] if not alive.is_empty() else null


## Potwór zaczyna szykować mocny cios i od razu wybiera, w kogo: dzięki temu gracz wie, kto ma się bronić.
static func aim(enemy: Battler, party: Array[Battler], rng: RandomNumberGenerator) -> Battler:
	enemy.charge.target = enemy_target(party, rng)
	return enemy.charge.target


## Kogo trafia zapowiedziany cios: wskazanego przy zapowiedzi, a gdy ten już leży, losowego stojącego.
static func heavy_target(enemy: Battler, party: Array[Battler], rng: RandomNumberGenerator) -> Battler:
	var aimed := enemy.charge.target
	enemy.charge.target = null
	return aimed if aimed and aimed.is_alive() else enemy_target(party, rng)


## W kogo z drużyny celują teraz szykowane ciosy (znak na karcie). Gdy stoi jeden bohater, nie ma czego wskazywać.
static func threatened(party: Array[Battler], enemies: Array[Battler]) -> Array[Battler]:
	var result: Array[Battler] = []
	if standing(party).size() < 2:
		return result
	for enemy in enemies:
		if enemy.is_alive() and enemy.is_charging() and enemy.charge.target and enemy.charge.target.is_alive():
			result.append(enemy.charge.target)
	return result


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
	if not _sure_hit(attacker, skill) and DamageRules.happens(attacker.status.value(StatusSet.Kind.BLINDED) * 100.0, rng):
		result.missed = true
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
	if _interrupts(attacker, target, skill, result):
		target.break_stance(attacker)
		result.interrupted = true
	if skill and skill.has_status and target.is_alive():
		SkillAction.inflict(attacker, skill, target)
		result.status_landed = true
	return result


## Czy trafiony cios przerywa szykowanie celu: trafił w jego słabość, był dość mocny dla tego ruchu
## (EnemyMove.breaks_on_damage), doleciał z daleka (breaks_on_ranged) albo trafili już obaj bohaterowie (breaks_on_both).
static func _interrupts(attacker: Battler, target: Battler, skill: Skill, result: StrikeResult) -> bool:
	if not target.is_alive() or not target.is_charging():
		return false
	var together := TeamRules.note_hit(attacker, target)
	var move := target.charge.move
	var needed := move.breaks_on_damage
	return together or move.breaks_on_ranged and RangedRule.is_ranged(attacker, skill) or result.affinity == Element.Affinity.WEAK or (needed > 0.0 and result.damage >= needed * target.max_hp())


## Zapowiedziany mocny cios potwora: nie da się go uniknąć ani nie jest krytyczny (gracz wie, co go
## czeka). Przyjęty w osłonie boli mniej i przełamuje atakującego (nie każdy cios na to pozwala);
## trujący zostawia truciznę, w osłonie o połowę słabszą; wysysanie i korzenie osłona zatrzymuje całkiem.
static func heavy_strike(attacker: Battler, target: Battler, rng: RandomNumberGenerator) -> StrikeResult:
	var result := StrikeResult.new()
	var move := attacker.charge.move
	var braced := target.is_braced() and not move.pierces_brace
	_land(attacker, target, rng.randi_range(move.damage_min, move.damage_max), null, result, move.pierces_brace)
	if move.poison > 0 and target.is_alive():
		var dose := ceili(move.poison / 2.0) if braced else move.poison
		target.status.add(StatusSet.Kind.POISONED, move.poison_turns, dose)
		result.poisoned = true
	if move.drain and not braced and attacker.is_alive():
		result.drained = attacker.heal(result.damage)
	if move.snare_turns > 0 and not braced and target.is_alive():
		target.status.add(StatusSet.Kind.SNARED, move.snare_turns)
		result.snared = true
	if move.blind_turns > 0 and not braced and target.is_alive():
		target.status.add(StatusSet.Kind.BLINDED, move.blind_turns, BLIND_MISS)
		result.blinded = true
	if braced and move.breaks_on_brace and target.is_alive() and attacker.is_alive():
		attacker.break_stance(target)
		result.broke_stance = true
	return result


## Zapowiedziane wsparcie: wzmacnia albo leczy `caller` i wszystkie stojące potwory z `pack`; zwraca, kto ile HP odzyskał.
static func rally(caller: Battler, pack: Array[Battler]) -> Dictionary:
	var healed := {}
	var move := caller.charge.move
	for member in standing(pack):
		if move.rally > 0.0:
			member.status.add(StatusSet.Kind.POWER_UP, move.rally_turns, move.rally, member == caller)
		if move.rally_heal > 0.0:
			healed[member] = member.heal(ceili(member.max_hp() * move.rally_heal))
	return healed


## Wspólny koniec ciosu: efekty obu stron, przełamanie celu, Obrona, HP i paski Crux.
static func _land(attacker: Battler, target: Battler, damage: int, skill: Skill, result: StrikeResult,
		pierced := false) -> void:
	var modifiers := attacker.status.dealt_multiplier() * target.status.taken_multiplier(pierced)
	if target.is_broken():
		modifiers *= Charge.BROKEN_MULTIPLIER * (skill.broken_bonus if skill else 1.0)
	damage = maxi(roundi(damage * modifiers), 1)
	result.damage = target.take_damage(DamageRules.mitigate(damage, DamageRules.defense_against(target, result.element)), pierced)
	attacker.crux.on_dealt(result.damage, target.max_hp())
	target.crux.on_taken(result.damage, target.max_hp())
	result.scorched = FireRules.scorch(attacker, target)


## Cios Crux i wspólna technika zawsze trafiają (nie da się przed nimi zrobić uniku).
static func _sure_hit(attacker: Battler, skill: Skill) -> bool:
	return skill != null and (skill == attacker.stats.crux_skill or skill.partner != null)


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


## Po wygranej i po ucieczce powaleni wstają z 1 HP, żeby nie chodzić po mapie nieprzytomnym.
static func raise_fallen(party: Array[Battler]) -> void:
	for member in party:
		member.get_up()


## Stojący (żywi) walczący, w tej samej kolejności.
static func standing(list: Array[Battler]) -> Array[Battler]:
	return list.filter(func(b: Battler) -> bool: return b.is_alive())
