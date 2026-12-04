class_name Guard
extends RefCounted
## Pancerz potwora (np. śluzowa skorupa King Slime'a): dopóki jest cały, zwykłe ataki się od niego
## odbijają (0 obrażeń). Umiejętność rozbijająca pancerz (Skill.breaks_guard) go rozbija i zadaje
## obrażenia; po `regrow_turns` rundach pancerz odrasta.

var regrow_turns: int
var turns_left := 0  ## ile rund do odrośnięcia; 0 = pancerz cały


func _init(turns: int) -> void:
	regrow_turns = turns


func is_up() -> bool:
	return turns_left == 0


## Czy pancerz zatrzyma cios (`skill` = null to zwykły atak).
func blocks(skill: Skill) -> bool:
	return is_up() and not (skill and skill.breaks_guard)


## Czy cios rozbije pancerz.
func breaks(skill: Skill) -> bool:
	return is_up() and skill != null and skill.breaks_guard


func shatter() -> void:
	turns_left = regrow_turns


## Początek kolejnej rundy; zwraca true, gdy pancerz właśnie odrósł.
func tick() -> bool:
	if turns_left == 0:
		return false
	turns_left -= 1
	return turns_left == 0
