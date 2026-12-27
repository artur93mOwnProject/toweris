class_name HuntQuest
extends Resource
## Zadanie „pokonaj potwora” (dane w data/quests/*.tres): trwa od `active_flag` (przyjęte) do `done_flag`,
## którą ustawia pokonany potwór (Monster.defeat_flag). Tak samo działa droga do celu (capital_road.tres). Na ekranie widać tylko cel, bez licznika.

@export var active_flag := ""
@export var done_flag := ""
@export var outrun_by := ""  ## późniejsza flaga, która też kończy cel (zapis gry sprzed dodania tego kroku); pusta = brak
@export var goal_text := ""  ## klucz tłumaczenia celu, np. „Odyniec przy źródle”


func is_active(has_flag: Callable) -> bool:
	if not outrun_by.is_empty() and has_flag.call(outrun_by):
		return false
	return has_flag.call(active_flag) and not has_flag.call(done_flag)
