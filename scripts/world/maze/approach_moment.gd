class_name ApproachMoment
extends WalkAwayMoment
## Zdarzenie, gdy bohater podejdzie do miejsca `spot` na `distance` kratek (np. ściana komory bierze oddech).
## Reszta jak w WalkAwayMoment: dźwięk, drżenie ziemi, dialog i flaga, raz w grze.


func is_due(hero_cell: Vector2i, has_flag: Callable) -> bool:
	var gap := (hero_cell - spot).abs()
	return maxi(gap.x, gap.y) <= distance and FlagGate.new(needs_flag, sets_flag).is_open(has_flag)
