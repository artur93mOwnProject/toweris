class_name BattleRules
extends RefCounted
## Reguły walki bez sceny (do testów): kiedy walka się kończy, kogo kto atakuje, ile PD za zwycięstwo i kto
## je dostaje. Battle tylko o nie pyta i pokazuje wynik; kolejność ruchów w rundzie jest w TurnOrder,
## ucieczka w FleeRule, obrażenia w Battler.

enum Outcome { ONGOING, WON, LOST }


## Czy walka trwa, czy któraś strona już leży.
static func outcome(party: Array[Battler], enemies: Array[Battler]) -> Outcome:
	if standing(enemies).is_empty():
		return Outcome.WON
	if standing(party).is_empty():
		return Outcome.LOST
	return Outcome.ONGOING


## Cel ciosu bohatera: pierwszy stojący potwór (później wybór celu w kwiecie). null = nikt nie stoi.
static func hero_target(enemies: Array[Battler]) -> Battler:
	var alive := standing(enemies)
	return alive[0] if not alive.is_empty() else null


## Cel ciosu potwora: losowy stojący bohater. null = nikt nie stoi.
static func enemy_target(party: Array[Battler], rng: RandomNumberGenerator) -> Battler:
	var alive := standing(party)
	return alive[rng.randi() % alive.size()] if not alive.is_empty() else null


## PD za wygraną: suma nagród wszystkich potworów z walki.
static func xp_reward(enemies: Array[Battler]) -> int:
	var xp := 0
	for enemy in enemies:
		xp += enemy.stats.xp_reward
	return xp


## Kto dostaje PD: tylko bohaterowie, którzy dotrwali do końca walki (jak w FF).
static func rewarded(party: Array[Battler]) -> Array[Battler]:
	return standing(party)


## Stojący (żywi) walczący, w tej samej kolejności.
static func standing(list: Array[Battler]) -> Array[Battler]:
	return list.filter(func(b: Battler) -> bool: return b.is_alive())
