class_name SkillLoadout
extends RefCounted
## Umiejętności postaci bez sceny (do testów): wszystkie poznane i najwyżej MAX przygotowanych, które
## widać w walce. Przygotowane wybiera się poza walką; nowa umiejętność sama trafia do przygotowanych,
## jeśli jest miejsce. Przygotowane są zawsze w kolejności nauki.

const MAX := 8

var known: Array[Skill] = []
var prepared: Array[Skill] = []


func learn(skill: Skill) -> void:
	if known.has(skill):
		return
	known.append(skill)
	if not is_full():
		prepared.append(skill)


func is_prepared(skill: Skill) -> bool:
	return prepared.has(skill)


func is_full() -> bool:
	return prepared.size() >= MAX


## Przygotowuje albo odkłada poznaną umiejętność; false, gdy nic się nie zmieniło (pełny zestaw
## albo umiejętność nieznana).
func toggle(skill: Skill) -> bool:
	if prepared.has(skill):
		prepared.erase(skill)
		return true
	if is_full() or not known.has(skill):
		return false
	var chosen := prepared.duplicate()
	chosen.append(skill)
	prepared = known.filter(func(k: Skill) -> bool: return chosen.has(k))  # kolejność nauki
	return true
