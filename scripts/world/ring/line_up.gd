class_name LineUp
extends StagedScene
## Wyjście na plac egzaminu: po fladze `flag` wszyscy, którzy zdali (`line`), ustawiają się w rzędzie przed drzwiami,
## bohater na końcu. Drzwi się otwierają, rząd wychodzi, a za nim bohater, od razu na następną mapę.

const OPEN_TIME := 0.5

@export var flag := ""
@export var line: Array[String] = []  ## nazwy postaci, od pierwszej przy drzwiach
@export var front := Vector2i.ZERO  ## kratka pierwszej osoby; reszta za nią w dół
@export var gap := 2  ## co tyle kratek stoi następna osoba
@export var exit_name := ""
@export var call_dialogue: Dialogue  ## strażniczka woła do rzędu
@export var go_dialogue: Dialogue  ## drzwi już otwarte


func _ready() -> void:
	super()
	Game.flag_set.connect(func(set_flag: String) -> void:
		if set_flag == flag:
			perform(_walk_out))


## Kratka osoby numer `index` w rzędzie.
func place(index: int) -> Vector2i:
	return front + Vector2i.DOWN * gap * index


func _walk_out() -> void:
	await DialogueService.play(call_dialogue)
	var people := cast(line)
	var moves: Array[Callable] = []
	for i in people.size():
		moves.append(send.bind(people[i], place(i), Vector2i.UP))
	moves.append(lead_hero.bind(place(people.size()), Vector2i.UP))
	await together(moves)
	var exit := get_parent().get_node(exit_name) as MapExit
	var door := Door.at(get_tree(), exit.cell)
	if door:
		Sound.play(&"door")
		door.set_open(true)
	await wait(OPEN_TIME)
	await DialogueService.play(go_dialogue)
	moves.clear()
	for person in people:
		person.set_staged(true)
		moves.append(_leave.bind(person, exit.cell + Vector2i.DOWN))
	moves.append(lead_hero.bind(exit.cell + Vector2i.DOWN, Vector2i.UP))
	await together(moves)
	await hero().stroll(Vector2i.UP, STEP_TIME / pace)
	Game.change_map(exit.target_map, exit.spawn_cell, exit.spawn_facing)


func _leave(person: Townsperson, doorstep: Vector2i) -> void:
	await person.go_to(doorstep, true)
	await person.leave(Vector2i.UP)
