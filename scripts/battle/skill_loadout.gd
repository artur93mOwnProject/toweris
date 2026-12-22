class_name SkillLoadout
extends RefCounted
## Umiejętności postaci bez sceny (do testów): wszystkie poznane (bez limitu) i włożone w miejsca kwiatu.
## Każdy płatek ma 4 pierścienie po PER_RING miejsc; pierścień otwiera się z etapem bloomu postaci
## (nasiono 2 miejsca, kiełek 4, pąk 6, rozkwit 8). Miejsce przyjmuje umiejętność swojego płatka z tego samego
## albo niższego etapu (Skill.stage), nigdy wyższego. Wszystko, co jest w kwiecie, postać bierze do walki.
## Nowa umiejętność sama trafia w pierwsze wolne pasujące miejsce. Rangi (0–MAX_RANK) wzmacniają moc.

const PER_RING := 2  ## miejsca na jednym pierścieniu płatka (lewe i prawe)
const STAGES := 4  ## etapy bloomu: nasiono, kiełek, pąk, rozkwit
const MAX_RANK := 3
const RANK_POWER := 0.2  ## każda ranga: +20% mocy umiejętności [?]

var known: Array[Skill] = []
## Umiejętności w kwiecie, czyli do walki: po kolei płatki (Petal.ORDER), pierścienie od środka, strony.
var prepared: Array[Skill]:
	get:
		var result: Array[Skill] = []
		for petal in Petal.ORDER:
			for ring in STAGES:
				for side in PER_RING:
					var skill := at(petal, ring, side)
					if skill:
						result.append(skill)
		return result

var _places := {}  # Vector3i(płatek, pierścień, strona) -> Skill
var _ranks := {}  # Skill -> ranga 1–MAX_RANK (brak wpisu = ranga 0)


## Zapamiętuje umiejętność i wkłada ją w pierwsze wolne pasujące miejsce na pierścieniach otwartych
## do etapu `open_stage` (jeśli takie jest).
func learn(skill: Skill, open_stage := 0) -> void:
	if known.has(skill):
		return
	known.append(skill)
	for ring in range(skill.stage, mini(open_stage, STAGES - 1) + 1):
		for side in PER_RING:
			if at(skill.petal, ring, side) == null:
				_places[Vector3i(skill.petal, ring, side)] = skill
				return


## Umiejętność w miejscu kwiatu albo null (wolne).
func at(petal: Petal.Kind, ring: int, side: int) -> Skill:
	return _places.get(Vector3i(petal, ring, side))


## Czy umiejętność pasuje do miejsca na pierścieniu `ring`: ten sam płatek, etap umiejętności nie wyższy.
static func fits(skill: Skill, petal: Petal.Kind, ring: int) -> bool:
	return skill.petal == petal and skill.stage <= ring


## Znane umiejętności do wyboru w miejscu płatka `petal` na pierścieniu `ring` (kolejność nauki).
func choices(petal: Petal.Kind, ring: int) -> Array[Skill]:
	return known.filter(func(s: Skill) -> bool: return fits(s, petal, ring))


## Wkłada znaną umiejętność w miejsce (null = opróżnia je). Umiejętność stojąca już gdzie indziej
## przechodzi tutaj. `open_stage`: etap bloomu postaci (wyższe pierścienie zamknięte). False, gdy się nie da.
func place(petal: Petal.Kind, ring: int, side: int, skill: Skill, open_stage: int) -> bool:
	if ring > open_stage or ring >= STAGES or side >= PER_RING:
		return false
	var key := Vector3i(petal, ring, side)
	if skill == null:
		_places.erase(key)
		return true
	if not known.has(skill) or not fits(skill, petal, ring):
		return false
	for old: Vector3i in _places.keys():
		if _places[old] == skill:
			_places.erase(old)
	_places[key] = skill
	return true


func is_prepared(skill: Skill) -> bool:
	return _places.values().has(skill)


func rank(skill: Skill) -> int:
	return _ranks.get(skill, 0)


## Koszt w punktach podniesienia rangi `from` o jeden (0→1: 1, 1→2: 2, 2→3: 3).
static func rank_cost(from: int) -> int:
	return from + 1


## Podnosi rangę poznanej umiejętności (sprawdzanie punktów robi SkillTreeRules); false przy maksimum.
func raise(skill: Skill) -> bool:
	if not known.has(skill) or rank(skill) >= MAX_RANK:
		return false
	_ranks[skill] = rank(skill) + 1
	return true


## Punkty rozwoju wydane na rangi (tyle wraca po cofnięciu).
func spent_points() -> int:
	var total := 0
	for skill: Skill in _ranks:
		for from in rank(skill):
			total += rank_cost(from)
	return total


## Zeruje wszystkie rangi i zwraca wydane na nie punkty; umiejętności zostają poznane i w kwiecie.
func reset_ranks() -> int:
	var points := spent_points()
	_ranks.clear()
	return points


## Mnożnik obrażeń umiejętności z jej rangą.
func power_of(skill: Skill) -> float:
	return skill.power * rank_multiplier(skill)


## O ile ranga wzmacnia umiejętność (cios, leczenie, siłę efektu).
func rank_multiplier(skill: Skill) -> float:
	return 1.0 + RANK_POWER * rank(skill)
