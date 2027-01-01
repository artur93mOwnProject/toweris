class_name PlaceSwap
extends StagedScene
## Zmiana miejsc na oczach gracza: po fladze `flag` każdy, kto ma ją w `moves_with`, przechodzi na swoje nowe miejsce
## (np. pokonany schodzi z ringu, a następny rywal na niego wchodzi). Po powrocie na mapę stoi tam od razu.

@export var flag := ""


func _ready() -> void:
	super()
	Game.flag_set.connect(func(set_flag: String) -> void:
		if set_flag == flag:
			perform(_swap))


func _swap() -> void:
	var moves: Array[Callable] = []
	for person: Townsperson in get_tree().get_nodes_in_group("townspeople"):
		if person.moves_with == flag:
			moves.append(send.bind(person, person.moves_to, person.looks[0]))
	await together(moves)
