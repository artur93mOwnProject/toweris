class_name SendOff
extends StagedScene
## Świt przed labiryntem: pary czekają na placu, bohater do nich dochodzi, strażniczka wita wszystkich, brama w korzeniu
## się otwiera, a pary po kolei znikają w środku. Na końcu zostaje bohater ze swoim partnerem.
## Raz w grze, od flagi `needs_flag`; `done_flag` otwiera też bramę (RootGate.calm_flag).

const OPEN_TIME := 1.1
const BREATH := 0.35  ## przerwa między parami
const PAN_TIME := 0.8
const BEHIND := 1.0  ## o tyle kroków druga osoba z pary idzie za pierwszą

@export var needs_flag := ""
@export var done_flag := ""
@export var hero_stop := Vector2i.ZERO
@export var doorstep := Vector2i.ZERO  ## kratka tuż przed bramą
@export var greeting: Dialogue
@export var pairs: Array[PackedStringArray] = []  ## nazwy postaci, w kolejności wejścia
@export var farewells: Array[Dialogue] = []  ## kwestia każdej pary na progu
@export var partner := ""  ## czeka przy bramie na bohatera
@export var partner_stop := Vector2i.ZERO
@export var last_words: Dialogue
@export var look_up := 0  ## o tyle pikseli kamera unosi się na czas scenki, żeby było widać bramę


func _ready() -> void:
	super()
	assert(pairs.size() == farewells.size(), "każda para mówi coś na progu")
	if FlagGate.new(needs_flag, done_flag).is_open(Game.has_flag):
		_begin.call_deferred()


func _begin() -> void:
	while Game.changing_map:
		get_tree().paused = true
		await get_tree().process_frame
	await perform(_send_everyone)


func _send_everyone() -> void:
	await lead_hero(hero_stop, Vector2i.UP)
	await _pan(-look_up)
	await DialogueService.play(greeting)
	Game.set_flag(done_flag)
	await wait(OPEN_TIME)
	for i in pairs.size():
		await _send_pair(cast(Array(Array(pairs[i]), TYPE_STRING, "", null)), farewells[i])
		await wait(BREATH)
	var friends := cast([partner] as Array[String])
	if not friends.is_empty():
		await send(friends[0], partner_stop, Vector2i.DOWN)
	await DialogueService.play(last_words)
	await _pan(0)


## Kamera bohatera przesuwa się w pionie o całe piksele.
func _pan(target: int) -> void:
	var camera := hero().get_node("Camera") as Camera2D
	var from := camera.position.y
	var time := 0.0
	while time < PAN_TIME:
		await get_tree().process_frame
		time += get_process_delta_time() * pace
		camera.position.y = roundf(lerpf(from, target, smoothstep(0.0, PAN_TIME, time)))


func _send_pair(people: Array[Townsperson], words: Dialogue) -> void:
	if people.is_empty():
		return
	for person in people:
		person.set_staged(true)
	var moves: Array[Callable] = []
	for i in people.size():
		moves.append(_approach.bind(people[i], doorstep + Vector2i.DOWN * i))
	await together(moves)
	await DialogueService.play(words)
	moves.clear()
	for i in people.size():
		moves.append(_enter.bind(people[i], i))
	await together(moves)


func _approach(person: Townsperson, target: Vector2i) -> void:
	await person.go_to(target, true)
	person.face(Vector2i.UP)


func _enter(person: Townsperson, order: int) -> void:
	await wait(STEP_TIME * BEHIND * order)
	await person.go_to(doorstep, true)
	await person.leave(Vector2i.UP)
