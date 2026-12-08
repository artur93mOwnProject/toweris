class_name Interactable
extends MapObject
## Postać albo obiekt na mapie, z którym bohater wchodzi w interakcję (mama, mieszkańcy, pieniek
## z siekierą): stoi na swojej kratce, blokuje ruch i reaguje, gdy bohater stanie obok, patrzy na nią
## i naciśnie klawisz akcji (Enter). Co się dzieje, zależy od flag fabularnych (`talk`);
## samą rozmowę prowadzi mapa (FloorMap). Jeśli któraś rozmowa ma znacznik („!”, „?”, błysk),
## nad obiektem sam pojawia się QuestMarkerView.

@export var talk: Talk
## Flaga ustawiana, gdy rozmowa „kończy” obiekt (np. kloc porąbany); obiekt wtedy znika z mapy,
## także przy ponownym wejściu na mapę. Pusta = obiekt zostaje na zawsze.
@export var done_flag := ""
## Potwór pilnujący obiektu (np. slime przy kłodzie): dopóki jest na mapie, zamiast rozmowy
## FloorMap pokazuje `guarded_dialogue` i zaczyna walkę ze strażnikiem.
@export var guard: Monster
@export var guarded_dialogue: Dialogue


func _ready() -> void:
	super()
	add_to_group("interactables")
	if _is_done():
		_remove()
		return
	Game.flag_set.connect(_on_flag_set)
	if talk != null and talk.has_markers():
		add_child(QuestMarkerView.new(talk))


## Strażnik, jeśli jeszcze pilnuje obiektu; inaczej null.
func active_guard() -> Monster:
	if is_instance_valid(guard) and guard.is_present():
		return guard
	return null


## Czy klawisz akcji coś teraz zrobi (strażnik albo pasująca rozmowa).
func has_action(context: TalkContext) -> bool:
	return active_guard() != null or (talk != null and talk.pick(context) != null)


func _on_flag_set(_flag: String) -> void:
	if _is_done():
		_remove()


func _is_done() -> bool:
	return not done_flag.is_empty() and Game.has_flag(done_flag)


## Znika od razu z grup (nie blokuje już ruchu ani rozmów) i z mapy na końcu klatki.
func _remove() -> void:
	remove_from_group("interactables")
	remove_from_group("blockers")
	queue_free()
