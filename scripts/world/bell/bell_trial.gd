class_name BellTrial
extends Node
## Próba dzwonu w Gildii: po fladze `watch_flag` kandydaci po kolei podchodzą, uderzają i odchodzą (BellTurn), licznik
## pokazuje punkty, a kto nie dobije do progu, wychodzi na miasto. Po `strike_flag` uderza bohater: dzwon milczy.
## Gdy odezwie się za jego plecami (WalkAwayMoment), licznik szaleje i staje na `hero_score`. Świat stoi, dopóki trwa scena; Enter ją przyspiesza.

const WINDUP := 0.3
const HOLD := 0.9  ## tyle widać wynik
const LUNGE := 5.0  ## piksele wypadu przy uderzeniu
const LUNGE_TIME := 0.09
const SHAKE_FROM := 3  ## od tej siły drży ekran
const SHAKE_STEP := 0.05
const STEP_TIME := 0.2
const FAST := 3.0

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
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_board)
	set_process(false)
	Game.flag_set.connect(_on_flag_set)
	_listen_to_the_answer.call_deferred()


func _process(_delta: float) -> void:
	var pace := FAST if Input.is_action_pressed("ui_accept") else 1.0
	_board.speed = pace
	for person: Townsperson in get_tree().get_nodes_in_group("townspeople"):
		if person.staged:
			person.step_time = STEP_TIME / pace


func _on_flag_set(flag: String) -> void:
	if flag == watch_flag:
		_perform(_candidates)
	elif flag == strike_flag:
		_perform(_hero_strikes)


func _listen_to_the_answer() -> void:
	for moment: WalkAwayMoment in get_tree().get_nodes_in_group("walk_away_moments"):
		moment.started.connect(_on_answer.bind(moment.lead_time))


## Zatrzymuje świat na czas sceny; cele i znaczniki znikają, żeby nie zdradzały, co dalej.
func _perform(scene: Callable) -> void:
	get_tree().paused = true
	await get_tree().process_frame
	while DialogueService.is_playing:
		await get_tree().process_frame
	_show_hints(false)
	_bell.process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(true)
	await scene.call()
	set_process(false)
	_board.hide()
	_bell.process_mode = Node.PROCESS_MODE_INHERIT
	_show_hints(true)
	get_tree().paused = false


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
	await _wait(WINDUP)
	await _lunge(person, person.facing)
	await _sound_the_bell(turn.score, turn.sound)
	await _wait(HOLD)
	if turn.after:
		_board.hide()
		await DialogueService.play(turn.after)
	_send_off(person, turn, home, look)


## Odchodzi, gdy następna osoba już rusza.
func _send_off(person: Townsperson, turn: BellTurn, home: Vector2i, look: Vector2i) -> void:
	_walking += 1
	match turn.leaves:
		BellTurn.Leaves.STAYS:
			await person.go_to(home)
			person.face(look)
			person.set_staged(false)
		BellTurn.Leaves.TO_ARENA:
			await person.go_to(arena_door)
			await person.leave(Vector2i.UP)
		BellTurn.Leaves.HOME:
			await person.go_to(front_door)
			await person.leave(Vector2i.DOWN)
	_walking -= 1


func _hero_strikes() -> void:
	var hero := get_tree().get_first_node_in_group("hero") as Hero
	_board.announce(Game.party[0].display_name())
	await _wait(WINDUP)
	hero.play_motion(Motion.ATTACK)
	await _lunge(hero, hero.facing)  # może stać z każdej strony dzwonu
	await _sound_the_bell(0, "bell_silent")
	await _wait(HOLD)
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


func _wait(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		await get_tree().process_frame
		left -= get_process_delta_time() * _board.speed


func _show_hints(on: bool) -> void:
	get_tree().call_group("quest_markers", "set_modulate", Color.WHITE if on else Color.TRANSPARENT)
	var hud := get_parent().get_node_or_null("QuestHud") as CanvasLayer
	if hud:
		hud.visible = on
