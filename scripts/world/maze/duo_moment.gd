class_name DuoMoment
extends Node
## Po walce, która ustawia flagę `flag` (strażnik labiryntu), bohater z towarzyszem odkrywają wspólną technikę (DuoDiscovery).
## Gdy gracz wczyta grę między walką a odkryciem, scena gra zaraz po wejściu na mapę.

@export var flag := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var map := get_parent() as FloorMap
	if map:
		map.battle_finished.connect(func(_monster: Monster, _result: Battle.Result) -> void: _present.call_deferred())
	_present.call_deferred()


func _present() -> void:
	if not Game.has_flag(flag):
		return  # także po przegranej: mapa zaraz się przeładuje razem z tym węzłem
	while Game.changing_map or DialogueService.is_playing:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	await DuoDiscovery.present(get_parent())
