class_name BellTrial
extends StagedScene
## Próba dzwonu w Gildii: po fladze `watch_flag` kandydaci po kolei podchodzą, uderzają i odchodzą (BellTurn), licznik
## pokazuje punkty. Kto nie dobije do progu, wychodzi na miasto, reszta czeka w sali na wspólne wyjście (LineUp). Po `strike_flag` uderza bohater: dzwon milczy.
## Gdy odezwie się za jego plecami (WalkAwayMoment), licznik szaleje i staje na `hero_score`.

const WINDUP := 0.3
const HOLD := 0.9  ## tyle widać wynik
const LUNGE := 5.0  ## piksele wypadu przy uderzeniu
const LUNGE_TIME := 0.09
const SHAKE_FROM := 3  ## od tej siły drży ekran
const SHAKE_STEP := 0.05

@export var turns: Array[BellTurn] = []
@export var bell_name := "HanatakaBell"
@export var strike_cell := Vector2i.ZERO  ## stąd się uderza, twarzą do dzwonu
@export var watch_flag := ""
@export var strike_flag := ""
@export var silent_dialogue: Dialogue  ## po uderzeniu bohatera
@export var hero_score := 0  ## wynik, gdy dzwon w końcu mu odpowie
@export var arena_door := Vector2i.ZERO  ## kratka przed drzwiami na plac egzaminu
@export var front_door := Vector2i.ZERO  ## kratka przed wyjściem na miasto

var _board := BellBoard.new()
var _walking := 0

@onready var _bell: HanatakaBell = get_parent().get_node(bell_name)


func _ready() -> void:
	super()
	add_child(_board)
	Game.flag_set.connect(_on_flag_set)
	_listen_to_the_answer.call_deferred()


func _process(delta: float) -> void:
	super(delta)
	_board.speed = pace


func _on_flag_set(flag: String) -> void:
	if flag == watch_flag:
		perform(_ring_during.bind(_candidates))
	elif flag == strike_flag:
		perform(_ring_during.bind(_hero_strikes))


func _listen_to_the_answer() -> void:
	for moment: WalkAwayMoment in get_tree().get_nodes_in_group("walk_away_moments"):
		moment.started.connect(_on_answer.bind(moment.lead_time))


func _ring_during(scene: Callable) -> void:
	_bell.process_mode = Node.PROCESS_MODE_ALWAYS
	await scene.call()
	_board.hide()
	_bell.process_mode = Node.PROCESS_MODE_INHERIT


func _candidates() -> void:
	for turn in turns:
		var person := get_parent().get_node_or_null(turn.person) as Townsperson
		if person and not person.is_queued_for_deletion():
			await _take_turn(person, turn)
	while _walking > 0:
		await get_tree().process_frame


func _take_turn(person: Townsperson, turn: BellTurn) -> void:
	var home := person.cell
	var look := person.facing
	if turn.before:
		await DialogueService.play(turn.before)
	person.set_staged(true)
	_board.announce(tr(turn.name_key))
	await person.go_to(strike_cell)
	person.face(Vector2i.UP)
	await wait(WINDUP)
	await _lunge(person, person.facing)
	await _sound_the_bell(turn.score, turn.sound)
	await wait(HOLD)
	if turn.leaves_at_once:
		_send_off(person, turn, home, look)
	if turn.after:
		_board.hide()
		await DialogueService.play(turn.after)
	if not turn.leaves_at_once:
		_send_off(person, turn, home, look)


## Odchodzi, gdy następna osoba już rusza.
func _send_off(person: Townsperson, turn: BellTurn, home: Vector2i, look: Vector2i) -> void:
	_walking += 1
	match turn.leaves:
		BellTurn.Leaves.STAYS:
			await send(person, home, look)
		BellTurn.Leaves.TO_ARENA:
			await person.go_to(arena_door)
			var door := Door.at(get_tree(), arena_door + Vector2i.UP)
			Sound.play(&"door")
			door.set_open(true)
			await person.leave(Vector2i.UP)
			door.set_open(false)
		BellTurn.Leaves.HOME:
			await person.go_to(front_door)
			await person.leave(Vector2i.DOWN)
	_walking -= 1


func _hero_strikes() -> void:
	var striker := hero()
	_board.announce(Game.party[0].display_name())
	await wait(WINDUP)
	striker.play_motion(Motion.ATTACK)
	await _lunge(striker, striker.facing)  # może stać z każdej strony dzwonu
	await _sound_the_bell(0, "bell_silent")
	await wait(HOLD)
	_board.hide()
	await DialogueService.play(silent_dialogue)


func _sound_the_bell(score: int, sound: String) -> void:
	var power := BellScore.power(score)
	Sound.play(StringName(sound))
	_bell.ring(power)
	if power >= SHAKE_FROM:
		CameraDirector.new(get_viewport().get_camera_2d()).shake(CameraDirector.rumble(power - SHAKE_FROM + 1, power * 4), SHAKE_STEP)
	await _board.count(score)


## Krótki wypad w stronę dzwonu i z powrotem.
func _lunge(who: Node2D, direction: Vector2i) -> void:
	var at := who.position
	var tween := who.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(who, "position", at + Vector2(direction) * LUNGE, LUNGE_TIME)
	await tween.finished
	var back := who.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	back.tween_property(who, "position", at, LUNGE_TIME * 2.0)


func _on_answer(lead_time: float) -> void:
	_bell.process_mode = Node.PROCESS_MODE_ALWAYS
	_bell.ring(BellScore.POWERS.size())
	_board.go_wild(Game.party[0].display_name(), hero_score)
	await get_tree().create_timer(lead_time).timeout
	_board.hide()
	_bell.process_mode = Node.PROCESS_MODE_INHERIT
