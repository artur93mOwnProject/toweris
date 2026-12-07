class_name SkillLoadout
extends RefCounted
## Umiejętności postaci bez sceny (do testów): wszystkie poznane i przygotowane do walki, najwyżej
## PER_PETAL w każdym płatku (2 ataku, 2 obrony itd.). Przygotowane wybiera się poza walką; nowa
## umiejętność sama trafia do przygotowanych, jeśli w jej płatku jest miejsce. Przygotowane są zawsze
## w kolejności nauki. Ile umiejętności płatka postać może znać, zależy od etapu bloomu (capacity).
## Rangi umiejętności (0–MAX_RANK) wzmacniają ich moc.

const PER_PETAL := 2
const MAX := PER_PETAL * 5  ## wszystkie 5 płatków (Petal.ORDER) pełne
const MAX_RANK := 3
const RANK_POWER := 0.2  ## każda ranga: +20% mocy umiejętności [?]
const STAGES := 4  ## etapy bloomu: nasiono, kiełek, pąk, rozkwit

var known: Array[Skill] = []
var prepared: Array[Skill] = []
var _ranks := {}  # Skill -> ranga 1–MAX_RANK (brak wpisu = ranga 0)


func learn(skill: Skill) -> void:
	if known.has(skill):
		return
	known.append(skill)
	if not is_full(skill.petal):
		prepared.append(skill)


## Ile umiejętności jednego płatka zna postać na etapie bloomu `stage` (nasiono 2, kiełek 4, pąk 6, rozkwit 8).
static func capacity(stage: int) -> int:
	return PER_PETAL * (clampi(stage, 0, STAGES - 1) + 1)


## Znane umiejętności płatka: najpierw wzięte do walki, potem odłożone (w obu grupach kolejność nauki).
func petal_skills(petal: Petal.Kind) -> Array[Skill]:
	var own := known.filter(func(s: Skill) -> bool: return s.petal == petal)
	var result: Array[Skill] = []
	result.assign(own.filter(func(s: Skill) -> bool: return prepared.has(s))
			+ own.filter(func(s: Skill) -> bool: return not prepared.has(s)))
	return result


## Czy postać na etapie `stage` ma jeszcze miejsce na nową umiejętność w płatku `petal`.
func has_room(petal: Petal.Kind, stage: int) -> bool:
	return known.filter(func(s: Skill) -> bool: return s.petal == petal).size() < capacity(stage)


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


## Mnożnik obrażeń umiejętności z jej rangą.
func power_of(skill: Skill) -> float:
	return skill.power * (1.0 + RANK_POWER * rank(skill))


func is_prepared(skill: Skill) -> bool:
	return prepared.has(skill)


## Czy w płatku `petal` są już wszystkie miejsca zajęte.
func is_full(petal: Petal.Kind) -> bool:
	return prepared.filter(func(s: Skill) -> bool: return s.petal == petal).size() >= PER_PETAL


## Przygotowuje albo odkłada poznaną umiejętność; false, gdy nic się nie zmieniło (płatek pełny
## albo umiejętność nieznana).
func toggle(skill: Skill) -> bool:
	if prepared.has(skill):
		prepared.erase(skill)
		return true
	if is_full(skill.petal) or not known.has(skill):
		return false
	var chosen := prepared.duplicate()
	chosen.append(skill)
	prepared = known.filter(func(k: Skill) -> bool: return chosen.has(k))  # kolejność nauki
	return true
