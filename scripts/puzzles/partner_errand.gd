class_name PartnerErrand
extends StagedScene
## Zadanie dla towarzysza zagrane w ruchu, przy stojącym świecie (przecisnąć się przez szczelinę, strącić nasiono).
## Rzecz, która je zleca, dodaje ten węzeł do mapy i na niego czeka; po wszystkim znika.

const SQUEEZE_TIME := 0.35
const PULL_TIME := 0.35
const AIM_TIME := 0.25
const NEEDLE_SPEED := 420.0  ## piksele na sekundę
const NEEDLE := preload("res://assets/objects/labyrinth/needle.png")
const HAND := Vector2(0, -14)

var _partner: Partner


## Gra `scene` z towarzyszem `partner` na mapie `map`.
static func run(map: Node, partner: Partner, scene: Callable) -> void:
	var errand := PartnerErrand.new()
	errand.name = "PartnerErrand"
	errand._partner = partner
	map.add_child(errand, true)
	partner.set_staged(true)
	while partner.is_moving():
		await map.get_tree().process_frame
	await errand.perform(scene.bind(errand))
	partner.set_staged(false)
	errand.queue_free()


## Przez szczelinę `crack` (kratka ściany) na drugą stronę, do dźwigni, i z powrotem.
func pull_through(crack: Vector2i, landing: Vector2i, lever: SwitchObject) -> void:
	var door := crack + Vector2i.DOWN
	if hero().cell == door:
		await _make_room(door)
	await _partner.go_to(door)
	await _squeeze(crack - door, 0.0)
	_partner.place_at(landing)
	await _squeeze(Vector2i.ZERO, 1.0)
	await _partner.go_to(_beside(lever.cell, landing))
	_partner.face(lever.cell - _partner.cell)
	await wait(PULL_TIME)
	lever.use()
	await get_tree().process_frame
	while FarView.is_looking(get_tree()):
		await get_tree().process_frame
	get_tree().paused = true  # przejazd kamery puszcza świat, a scenka jeszcze trwa
	await wait(PULL_TIME)
	await _partner.go_to(landing)
	await _squeeze(Vector2i.ZERO, 0.0)
	_partner.place_at(door)
	_partner.face(Vector2i.DOWN)
	await _squeeze(Vector2i.ZERO, 1.0)


## Igła leci od towarzysza do punktu `target` (piksele mapy).
func throw_at(target: Vector2) -> void:
	var gap := target - _partner.position
	_partner.face(Vector2i(signi(roundi(gap.x)), 0) if absf(gap.x) > absf(gap.y) else Vector2i(0, signi(roundi(gap.y))))
	await wait(AIM_TIME)
	var needle := Sprite2D.new()
	needle.name = "Needle"
	needle.texture = NEEDLE
	needle.z_index = QuestMarkerView.LAYER_ABOVE_MAP
	needle.position = _partner.position + HAND
	needle.rotation = snappedf((target - needle.position).angle(), PI / 4.0)
	get_parent().add_child(needle, true)
	Sound.play(&"swing")
	var flight := needle.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	flight.tween_property(needle, "position", target.round(), needle.position.distance_to(target) / NEEDLE_SPEED)
	await flight.finished
	needle.queue_free()


## Towarzysz znika w szczelinie (albo z niej wychodzi): ciemnieje i zlewa się z cieniem.
func _squeeze(direction: Vector2i, alpha: float) -> void:
	if direction != Vector2i.ZERO:
		_partner.face(direction)
	var tint := Color.WHITE if alpha > 0.5 else Color(0.1, 0.08, 0.12, 0.0)
	var tween := _partner.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_partner, "modulate", tint, SQUEEZE_TIME / pace)
	await tween.finished


## Bohater odsuwa się sprzed szczeliny.
func _make_room(door: Vector2i) -> void:
	for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
		if hero().can_enter(door + side) and _partner.cell != door + side:
			await hero().stroll(side, STEP_TIME / pace)
			hero().stand(Vector2i.UP if side == Vector2i.DOWN else -side)
			return


## Wolna kratka obok dźwigni, najbliżej `from`.
func _beside(lever: Vector2i, from: Vector2i) -> Vector2i:
	var best := from
	for side in StrollPlan.DIRECTIONS:
		var spot := lever + side
		if hero().can_enter(spot) and (best == from or (spot - from).length_squared() < (best - from).length_squared()):
			best = spot
	return best
