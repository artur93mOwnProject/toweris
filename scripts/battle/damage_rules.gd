class_name DamageRules
extends RefCounted
## Wzory statystyk w walce (zatwierdzone 2026-12-09): jak Obrona zmniejsza obrażenia, jak Moc
## wzmacnia umiejętności i ile procent daje Szczęście. BattleRules.strike z nich korzysta.

const DEFENSE_SCALE := 10.0  ## obrażenia × SCALE / (SCALE + Obrona)
const POWER_STEP := 0.05  ## +5% obrażeń umiejętności za punkt Mocy
const CRIT_MULTIPLIER := 1.5
const DODGE_SHARE := 0.5  ## szansa na unik = połowa Szczęścia (w %)
const CHANCE_CAP := 25.0  ## najwyżej 25% na krytyk i na unik


## Mnożnik obrażeń umiejętności od Mocy postaci.
static func power_multiplier(power: int) -> float:
	return 1.0 + power * POWER_STEP


## O ile procent Obrona (zwykła albo magiczna) zmniejsza obrażenia (bez zaokrąglenia do 1).
static func reduction_percent(defense: int) -> float:
	return 100.0 * (1.0 - DEFENSE_SCALE / (DEFENSE_SCALE + maxi(defense, 0)))


## Obrażenia po Obronie (zwykłej albo magicznej); trafienie za co najmniej 1 zostaje za co najmniej 1.
static func mitigate(damage: int, defense: int) -> int:
	if damage <= 0:
		return damage
	return maxi(roundi(damage * DEFENSE_SCALE / (DEFENSE_SCALE + maxi(defense, 0))), 1)


## Obrona celu, która działa na cios: umiejętność z żywiołem zatrzymuje Obrona magiczna, resztę zwykła.
static func defense_against(target: Battler, skill: Skill) -> int:
	if skill and skill.element != Element.Kind.NONE:
		return target.magic_defense()
	return target.defense()


## Szansa (%) na cios krytyczny.
static func crit_chance(luck: int) -> float:
	return clampf(luck, 0.0, CHANCE_CAP)


## Szansa (%) na unik.
static func dodge_chance(luck: int) -> float:
	return clampf(luck * DODGE_SHARE, 0.0, CHANCE_CAP)


static func critical(damage: int) -> int:
	return roundi(damage * CRIT_MULTIPLIER)


## Czy zdarzenie o szansie `percent` zaszło; przy szansie 0 nie zużywa losowania (powtarzalne testy).
static func happens(percent: float, rng: RandomNumberGenerator) -> bool:
	return percent > 0.0 and rng.randf() * 100.0 < percent
