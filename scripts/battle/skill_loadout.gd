class_name SkillLoadout
extends RefCounted
## Umiejętności postaci bez sceny (do testów): wszystkie poznane i przygotowane do walki, najwyżej
## PER_PETAL w każdym płatku (2 ataku, 2 obrony itd.). Przygotowane wybiera się poza walką; nowa
## umiejętność sama trafia do przygotowanych, jeśli w jej płatku jest miejsce. Przygotowane są zawsze
## w kolejności nauki.

const PER_PETAL := 2
const MAX := PER_PETAL * 5  ## wszystkie 5 płatków (Petal.ORDER) pełne

var known: Array[Skill] = []
var prepared: Array[Skill] = []


func learn(skill: Skill) -> void:
	if known.has(skill):
		return
	known.append(skill)
	if not is_full(skill.petal):
		prepared.append(skill)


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
