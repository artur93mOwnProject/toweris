class_name StagedScene
extends Node
## Scenka na mapie, w której grają mieszkańcy (Townsperson) i bohater: świat stoi, znaczniki i cele znikają,
## a przytrzymany Enter przyspiesza całość. Klasy pochodne mówią, co się dzieje (perform).

const STEP_TIME := 0.2
const FAST := 3.0

var pace := 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)


func _process(_delta: float) -> void:
	pace = FAST if Input.is_action_pressed("ui_accept") else 1.0
	for person: Townsperson in get_tree().get_nodes_in_group("townspeople"):
		if person.staged:
			person.step_time = STEP_TIME / pace


## Gra scenkę `scene`, gdy skończy się rozmowa, która ją zaczęła. Scenka, która wychodzi na inną mapę, nie budzi świata.
func perform(scene: Callable) -> void:
	get_tree().paused = true
	await get_tree().process_frame
	while DialogueService.is_playing:
		await get_tree().process_frame
	_show_hints(false)
	set_process(true)
	await scene.call()
	if Game.changing_map:
		return
	set_process(false)
	_show_hints(true)
	get_tree().paused = false


func wait(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		await get_tree().process_frame
		left -= get_process_delta_time() * pace


## Wszystkie ruchy naraz; kończy, gdy skończy ostatni.
func together(moves: Array[Callable]) -> void:
	var left := [moves.size()]
	for move in moves:
		_run(move, left)
	while left[0] > 0:
		await get_tree().process_frame


## Postacie z listy nazw, które są teraz na mapie.
func cast(names: Array[String]) -> Array[Townsperson]:
	var people: Array[Townsperson] = []
	for person_name in names:
		var person := get_parent().get_node_or_null(person_name) as Townsperson
		if person and not person.is_queued_for_deletion():
			people.append(person)
	return people


## Postać idzie na kratkę `target`, staje twarzą w stronę `look` i wraca do swojego życia.
func send(person: Townsperson, target: Vector2i, look: Vector2i, in_line := false) -> void:
	person.set_staged(true)
	await person.go_to(target, in_line)
	person.face(look)
	person.set_staged(false)


func hero() -> Hero:
	return get_tree().get_first_node_in_group("hero") as Hero


## Bohater idzie na kratkę `target`; nie omija tych, którzy właśnie idą w tej samej scence.
func lead_hero(target: Vector2i, look: Vector2i) -> void:
	var who := hero()
	var movers := get_tree().get_nodes_in_group("townspeople").filter(func(t: Townsperson) -> bool: return t.staged)
	var is_open := func(c: Vector2i) -> bool: return who.can_enter(c) or movers.any(func(t: Townsperson) -> bool: return t.cell == c)
	for next in StrollPlan.find_path(who.cell, target, is_open):
		await who.stroll(next - who.cell, STEP_TIME / pace)
	who.stand(look)


func _run(move: Callable, left: Array) -> void:
	await move.call()
	left[0] -= 1


func _show_hints(on: bool) -> void:
	get_tree().call_group("quest_markers", "set_modulate", Color.WHITE if on else Color.TRANSPARENT)
	var hud := get_parent().get_node_or_null("QuestHud") as CanvasLayer
	if hud:
		hud.visible = on
