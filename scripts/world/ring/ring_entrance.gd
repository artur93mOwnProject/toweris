class_name RingEntrance
extends StagedScene
## Pierwsze wejście kandydatów na plac egzaminu: idą przed bohaterem w tym samym rzędzie, w którym wyszli z sali
## (LineUp), i rozchodzą się na swoje miejsca. Raz w grze, od flagi `needs_flag` do `done_flag`.

@export var needs_flag := ""
@export var done_flag := ""
@export var line: Array[String] = []  ## od pierwszej osoby; ich miejsca = kratki, na których stoją na mapie
@export var front := Vector2i.ZERO
@export var gap := 2
@export var hero_stop := Vector2i.ZERO  ## dokąd dochodzi bohater
@export var dialogue: Dialogue


func _ready() -> void:
	super()
	if FlagGate.new(needs_flag, done_flag).is_open(Game.has_flag):
		_enter.call_deferred()


func _enter() -> void:
	var people := cast(line)
	var homes: Array[Vector2i] = []
	for i in people.size():
		homes.append(people[i].cell)
		people[i].place_at(front + Vector2i.DOWN * gap * i)
		people[i].face(Vector2i.UP)
	while Game.changing_map:
		get_tree().paused = true
		await get_tree().process_frame
	await perform(_walk_in.bind(people, homes))


func _walk_in(people: Array[Townsperson], homes: Array[Vector2i]) -> void:
	Game.set_flag(done_flag)
	var moves: Array[Callable] = []
	for i in people.size():
		people[i].set_staged(true)
		moves.append(send.bind(people[i], homes[i], people[i].looks[0], true))
	moves.append(lead_hero.bind(hero_stop, Vector2i.UP))
	await together(moves)
	await DialogueService.play(dialogue)
