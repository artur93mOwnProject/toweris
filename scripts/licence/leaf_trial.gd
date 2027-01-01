class_name LeafTrial
extends StagedScene
## Trzecia część egzaminu pod drzwiami Hanataki: każda para dostaje jeden Liść i decyduje, komu się należy. Kto umie go
## oddać, zdaje, więc na końcu Liść dostaje każdy. Potem Liść trafia na szal bohatera (PinMoment), a w ręce Karta
## (CardScreen). Rozdział zamyka ChapterEnding. Gra po każdym wejściu na mapę, dopóki nie ma licencji.

const LEAF := preload("res://data/items/leaf_pin.tres")
const SAY := "res://data/dialogues/door3_%s.tres"
const STARTED := "exam_part_2_done"
const PAIR := "pair_helped"
const OFFERED := "leaf_offered"
const SHARED := "leaf_shared"
const LICENCE := "licence_earned"
const TAKEN := "leaf_taken"
const GIVEN := "leaf_given"

const CLERK := "WakabaClerk"
const WARDEN := "WakabaRingWarden"
const PARTNER := "DoorAsebi"
const DOOR := "TreeDoor"
const ENDING := "ChapterEnding"
const LEFT := Vector2i(15, 13)  ## tu staje para, twarzą do urzędnika
const RIGHT := Vector2i(17, 13)
const HERO_WAITS := Vector2i(15, 16)
const PARTNER_WAITS := Vector2i(17, 16)
const HERO_ASIDE := Vector2i(13, 13)  ## robią miejsce odchodzącym
const PARTNER_ASIDE := Vector2i(19, 13)
const HERO_START := Vector2i(16, 24)
const PARTNER_START := Vector2i(17, 24)
const WAY_OUT := Vector2i(16, 24)

const VIEW_DOOR := Vector2(264, 135)  ## środek ekranu: całe drzwi
const VIEW_TALK := Vector2(264, 214)  ## środek ekranu: ludzie nad oknem rozmowy
const RISE_TIME := 2.6
const LOWER_TIME := 1.6
const LOOK_TIME := 1.1
const BETWEEN := 0.35
const AWAKEN_TIME := 1.8
const HAND := Vector2(0, -34)  ## Liść w wyciągniętej ręce urzędnika

@export var turns: Array[LeafTurn] = []

var _camera: CameraDirector
var _leaf: LeafGift
var _on_the_way := 0


func _ready() -> void:
	super()
	if not Game.has_flag(LICENCE):
		_begin.call_deferred()


func _begin() -> void:
	while Game.changing_map:
		get_tree().paused = true
		await get_tree().process_frame
	await perform(_exam)
	(get_parent().get_node(ENDING) as ChapterEnding).begin(_camera)


func _exam() -> void:
	Game.set_flag(STARTED)
	_camera = CameraDirector.new(get_viewport().get_camera_2d())
	_camera.hold()
	await _arrive()
	await _say("arrive")
	await _say("pair" if Game.has_flag(PAIR) else "alone")
	await _say("suzu")
	await _say("rules")
	for turn in turns:
		await _take_turn(turn)
	await _hero_turn()
	await _verdict()
	await _licence()
	await _part_ways()


func _arrive() -> void:
	hero().place_at(HERO_START)
	_person(PARTNER).place_at(PARTNER_START)
	await together([_camera.move_to.bind(VIEW_DOOR, RISE_TIME), lead_hero.bind(HERO_WAITS, Vector2i.UP),
			send.bind(_person(PARTNER), PARTNER_WAITS, Vector2i.UP, true)] as Array[Callable])
	(get_parent().get_node(DOOR) as TreeDoor).flare()
	await wait(LOOK_TIME)
	await _camera.move_to(VIEW_TALK, LOWER_TIME)


## Para podchodzi, Liść przechodzi przez ich ręce i wszyscy wracają na swoje miejsca. Pary, której nie ma, nikt nie woła.
func _take_turn(turn: LeafTurn) -> void:
	var pair := cast(turn.people)
	if pair.size() < 2:
		return
	if turn.call:
		await DialogueService.play(turn.call)
	var homes: Array[Vector2i] = [pair[0].cell, pair[1].cell]
	await together([send.bind(pair[0], LEFT, Vector2i.UP), send.bind(pair[1], RIGHT, Vector2i.UP)] as Array[Callable])
	await _hold_out()
	for i in turn.passes.size():
		await _leaf.fly_to(pair[turn.passes[i]])
		await wait(BETWEEN)
		if i == 0:
			pair[0].face(Vector2i.RIGHT)
			pair[1].face(Vector2i.LEFT)
	await DialogueService.play(turn.talk)
	_leaf.vanish()
	await together([send.bind(pair[0], homes[0], Vector2i.RIGHT if homes[0].x < LEFT.x else Vector2i.LEFT),
			send.bind(pair[1], homes[1], Vector2i.RIGHT if homes[1].x < LEFT.x else Vector2i.LEFT)] as Array[Callable])


func _hero_turn() -> void:
	await _say("offer_call")
	await together([lead_hero.bind(LEFT, Vector2i.UP), send.bind(_person(PARTNER), RIGHT, Vector2i.UP)] as Array[Callable])
	await _hold_out()
	Game.set_flag(OFFERED)
	hero().stand(Vector2i.RIGHT)
	_person(PARTNER).face(Vector2i.LEFT)
	Game.flag_set.connect(_on_choice)
	await _say("offer")
	Game.flag_set.disconnect(_on_choice)
	while _on_the_way > 0:
		await get_tree().process_frame
	await _pass_leaf(_leaf.fly_over.bind(_middle()))  # kto by go nie wziął, na końcu trzymają go obaj
	await wait(LOOK_TIME)


## Liść rusza, gdy tylko padnie odpowiedź, jeszcze w trakcie rozmowy; trzymany razem zostaje między nimi.
func _on_choice(flag: String) -> void:
	match flag:
		TAKEN:
			_pass_leaf(_leaf.fly_to.bind(hero()))
		GIVEN:
			_pass_leaf(_leaf.fly_to.bind(_person(PARTNER)))


func _pass_leaf(flight: Callable) -> void:
	_on_the_way += 1
	await flight.call()
	_on_the_way -= 1


## Każdy dostaje swój Liść, a drzwi poznają ich wszystkich naraz.
func _verdict() -> void:
	hero().stand(Vector2i.UP)
	_person(PARTNER).face(Vector2i.UP)
	await _say("verdict")
	var lucky: Array[Node2D] = [hero(), _person(PARTNER)]
	for turn in turns:
		lucky.append_array(cast(turn.people))
	var flights: Array[Callable] = [_leaf.fly_to.bind(lucky[0])]
	for person: Node2D in lucky.slice(1):
		flights.append(_new_leaf().fly_to.bind(person))
	await together(flights)
	Game.set_flag(SHARED)
	Sound.play(&"power_up")
	await together([_camera.move_to.bind(VIEW_DOOR, LOWER_TIME), (get_parent().get_node(DOOR) as TreeDoor).awaken.bind(AWAKEN_TIME)] as Array[Callable])
	await wait(LOOK_TIME)
	await _camera.move_to(VIEW_TALK, LOWER_TIME)
	for person in lucky:
		for child in person.get_children():
			if child is LeafGift:
				child.vanish()
	await _say("passed")


## Przypięcie Liścia na szalu i Karta Cruxera. Liść dostaje cała drużyna, każdy raz.
func _licence() -> void:
	await _say("scarf")
	for member: Battler in Game.party:
		if not member.equipment.has_item(LEAF):
			Game.inventory.add(LEAF)
			member.equipment.equip(LEAF, Game.inventory)
	await PinMoment.present(self)
	await _say("fits")
	await _say("card")
	Game.set_flag(LICENCE)
	await CardScreen.present(self, Game.party[0], Game.bestiary, Game.has_flag)


func _part_ways() -> void:
	await _say("parting")
	var leaving: Array[Townsperson] = []
	for turn in turns:
		var pair := cast(turn.people)
		if turn.parting and not pair.is_empty():
			await DialogueService.play(turn.parting)
		leaving.append_array(pair)
	leaving.append_array(cast([CLERK, WARDEN]))
	await together([lead_hero.bind(HERO_ASIDE, Vector2i.RIGHT), send.bind(_person(PARTNER), PARTNER_ASIDE, Vector2i.LEFT)] as Array[Callable])
	var moves: Array[Callable] = []
	for i in leaving.size():
		moves.append(_walk_away.bind(leaving[i], i * BETWEEN))
	await together(moves)


## Schodzi drogą na południe i znika za brzegiem mapy.
func _walk_away(person: Townsperson, delay: float) -> void:
	await wait(delay)
	person.set_staged(true)
	await person.go_to(WAY_OUT, true)
	await person.leave(Vector2i.DOWN)


## Urzędnik wyciąga Liść w stronę pary.
func _hold_out() -> void:
	await wait(BETWEEN)
	_leaf = _new_leaf()
	Sound.play(&"item")
	await _leaf.fly_over(_middle())
	await wait(BETWEEN)


func _new_leaf() -> LeafGift:
	var leaf := LeafGift.new()
	get_parent().add_child(leaf)
	leaf.global_position = _person(CLERK).global_position + HAND
	return leaf


## Punkt między osobami z pary, na wysokości rąk.
func _middle() -> Vector2:
	return (Grid.to_position(LEFT) + Grid.to_position(RIGHT)) / 2.0 + Vector2(0, -20)


func _person(person_name: String) -> Townsperson:
	return get_parent().get_node(person_name) as Townsperson


func _say(part: String) -> void:
	await DialogueService.play(load(SAY % part))
