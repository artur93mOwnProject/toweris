class_name SpeedRule
extends RefCounted
## Tempo gry (bez sceny, do testów): gracz wybiera osobno tempo walki (×1, ×2, ×3) i marszu po mapie
## świata (×1, ×2). Dialogi, menu, przejścia i zwykłe mapy zawsze lecą normalnie.

enum Context { NORMAL, BATTLE, TRAVEL }

const NORMAL_SPEED := 1
const MAX_SPEED: Dictionary[Context, int] = {Context.BATTLE: 3, Context.TRAVEL: 2}

var _chosen: Dictionary[Context, int] = {Context.BATTLE: NORMAL_SPEED, Context.TRAVEL: NORMAL_SPEED}


## Co się teraz dzieje: dialog i zmiana mapy są ważniejsze niż walka, a walka niż pauza świata (walka też go pauzuje).
static func context_of(talking: bool, changing_map: bool, in_battle: bool, paused: bool, on_world_map: bool) -> Context:
	if talking or changing_map:
		return Context.NORMAL
	if in_battle:
		return Context.BATTLE
	if on_world_map and not paused:
		return Context.TRAVEL
	return Context.NORMAL


## Czy w tej chwili da się przełączać tempo.
static func can_change(context: Context) -> bool:
	return MAX_SPEED.has(context)


## Czas klatki bez przyspieszenia: dla przycisków, które trzeba trzymać (ucieczka), i migania znaków.
static func real_delta(delta: float) -> float:
	return delta / Engine.time_scale


func speed(context: Context) -> int:
	return _chosen.get(context, NORMAL_SPEED)


## Ustawia tempo wprost (z ustawień gracza), przycięte do dozwolonego.
func choose(context: Context, value: int) -> void:
	if can_change(context):
		_chosen[context] = clampi(value, NORMAL_SPEED, MAX_SPEED[context])


## Następne tempo; po najszybszym wraca normalne.
func cycle(context: Context) -> void:
	if can_change(context):
		_chosen[context] = _chosen[context] % MAX_SPEED[context] + NORMAL_SPEED
