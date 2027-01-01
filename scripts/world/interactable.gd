class_name Interactable
extends MapObject
## Postać albo obiekt na mapie, z którym bohater wchodzi w interakcję (mama, mieszkańcy, pieniek
## z siekierą): stoi na swojej kratce, blokuje ruch i reaguje, gdy bohater stanie obok, patrzy na nią
## i naciśnie klawisz akcji (Enter). Co się dzieje, zależy od flag fabularnych (`talk`);
## samą rozmowę prowadzi mapa (FloorMap). Jeśli któraś rozmowa ma znacznik („!”, „?”, błysk),
## nad obiektem sam pojawia się QuestMarkerView.

@export var talk: Talk
## Dodatkowe kratki (względem postaci), z których też da się z nią rozmawiać, choć ich nie zajmuje:
## np. sklepikarz za ladą, do którego bohater mówi nad blatem.
@export var reach_cells: Array[Vector2i] = []
## Tylko od przodu (np. dzwon): bohater musi stać pod obiektem i patrzeć w górę.
@export var front_only := false
## Flaga ustawiana, gdy rozmowa „kończy” obiekt (np. kloc porąbany); obiekt wtedy znika z mapy,
## także przy ponownym wejściu na mapę. Pusta = obiekt zostaje na zawsze.
@export var done_flag := ""
## Obiekt pojawia się dopiero po ustawieniu tej flagi (np. zmęczony odyniec po walce). Pusta = jest od początku.
@export var appear_flag := ""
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
	_set_present(_has_appeared())
	if talk != null and talk.has_markers():
		add_child(QuestMarkerView.new(talk))


## Czy bohater patrzący na kratkę `c` zwraca się do tej postaci (jej kratki albo kratki zasięgu, np. lada).
func addressed_at(c: Vector2i) -> bool:
	return blocks(c) or reach_cells.has(c - cell)


## Czy z tej strony można się zwrócić do obiektu; `facing` = kierunek patrzenia bohatera.
func accepts(facing: Vector2i) -> bool:
	return not front_only or facing == Vector2i.UP


## Strażnik, jeśli jeszcze pilnuje obiektu; inaczej null.
func active_guard() -> Monster:
	if is_instance_valid(guard) and guard.is_present():
		return guard
	return null


## Czy klawisz akcji coś teraz zrobi (strażnik albo pasująca rozmowa).
func has_action(context: TalkContext) -> bool:
	return active_guard() != null or (talk != null and talk.pick(context) != null)


## Klawisz akcji na rzeczy, która działa sama, bez rozmowy (np. latarnia); true = już zadziałała.
func use() -> bool:
	return false


## Bohater z kratki `_from` zaczyna rozmowę (postacie odwracają się do niego).
func attend(_from: Vector2i) -> void:
	pass


## Postać schodzi z mapy na czas pojedynku (`away`), bo w walce zastępuje ją potwór, i wraca po nim.
func step_aside(away: bool) -> void:
	_set_present(not away)


func _on_flag_set(_flag: String) -> void:
	if _is_done():
		_remove()
	elif not appear_flag.is_empty() and not visible and _has_appeared():
		_set_present(true)


func _has_appeared() -> bool:
	return appear_flag.is_empty() or Game.has_flag(appear_flag)


## Nieobecny obiekt nie blokuje drogi i nie da się z nim rozmawiać.
func _set_present(present: bool) -> void:
	visible = present
	for group: String in ["interactables", "blockers"]:
		if present:
			add_to_group(group)
		elif is_in_group(group):
			remove_from_group(group)


func _is_done() -> bool:
	return not done_flag.is_empty() and Game.has_flag(done_flag)


## Znika od razu z grup (nie blokuje już ruchu ani rozmów) i z mapy na końcu klatki.
func _remove() -> void:
	remove_from_group("interactables")
	remove_from_group("blockers")
	queue_free()
