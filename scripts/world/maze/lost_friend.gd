class_name LostFriend
extends StagedScene
## Zniknięcie Suzu: Torika woła w pustym korzeniu, bohater z partnerem dobiegają, na ziemi leżą czerwony płatek i torba
## z bułkami. Torika zabiera torbę i wraca w ciemność, a bohater z partnerem zostają sami.
## Raz w grze, zaraz po wejściu na mapę od flagi `needs_flag`.

const HUSH := 0.7  ## cisza między kwestiami
const TURN_TIME := 0.45

@export var needs_flag := ""
@export var done_flag := ""
@export var seeker := ""  ## nazwa postaci, która szuka
@export var partner := ""
@export var bag := ""  ## nazwa węzła z torbą; znika, gdy Torika ją podnosi
@export var search_stops: Array[Vector2i] = []  ## tam szuka, zanim zobaczy bohatera
@export var bag_stop := Vector2i.ZERO  ## kratka obok torby
@export var hero_stop := Vector2i.ZERO
@export var partner_stop := Vector2i.ZERO
@export var way_out := Vector2i.ZERO  ## tędy odchodzi
@export var out_direction := Vector2i.DOWN
@export var calling: Dialogue
@export var finding: Dialogue
@export var goodbye: Dialogue
@export var after: Dialogue


func _ready() -> void:
	super()
	if FlagGate.new(needs_flag, done_flag).is_open(Game.has_flag):
		_begin.call_deferred()


func _begin() -> void:
	while Game.changing_map:
		get_tree().paused = true
		await get_tree().process_frame
	await perform(_play)


func _play() -> void:
	var searching := cast([seeker] as Array[String])[0]
	var friends := cast([partner] as Array[String])
	searching.set_staged(true)
	for stop in search_stops:
		await searching.go_to(stop)
		for look: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:
			searching.face(look)
			await wait(TURN_TIME)
	var moves: Array[Callable] = [lead_hero.bind(hero_stop, Vector2i.UP)]
	for friend in friends:
		friend.set_staged(true)
		moves.append(friend.go_to.bind(partner_stop, true))
	await together(moves)
	for friend in friends:
		friend.face(Vector2i.UP)
	searching.face(Vector2i.DOWN)
	await DialogueService.play(calling)
	await searching.go_to(bag_stop)
	await wait(HUSH)
	await DialogueService.play(finding)
	await DialogueService.play(goodbye)
	(get_parent().get_node(bag) as Node2D).hide()
	Sound.play(&"item")
	await wait(HUSH)
	await searching.go_to(way_out, true)
	await searching.leave(out_direction)
	await wait(HUSH)
	for friend in friends:
		friend.face(Vector2i(signi(hero().cell.x - friend.cell.x), 0))
	await DialogueService.play(after)
	for friend in friends:
		friend.set_staged(false)
	Game.set_flag(done_flag)
