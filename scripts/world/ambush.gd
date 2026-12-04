class_name Ambush
extends Node
## Zasadzka przy wyjściu z mapy: gdy fabuła ustawi `trigger_flag` (np. zebrane całe drewno), a bohater
## chce wyjść z mapy, ukryty potwór (Monster.ambush_only) wyskakuje przed niego z zaskoczenia: ziemia się
## trzęsie, leci dialog, potem FloorMap zaczyna walkę. Po przegranej potwór znów się chowa i zasadzka
## czeka na kolejną próbę wyjścia; po wygranej (`monster.defeat_flag`) już się nie powtarza.

const SHAKE_STRENGTH := 3.0  ## piksele
const SHAKE_STEPS := 8
const SHAKE_STEP_TIME := 0.05

@export var monster: Monster
@export var trigger_flag := ""
@export var dialogue: Dialogue


func _ready() -> void:
	add_to_group("ambushes")
	assert(monster == null or (monster.ambush_only and not monster.defeat_flag.is_empty()),
		"Potwór z zasadzki ma być ukryty (ambush_only) i mieć defeat_flag")


## Czy zasadzka czeka na bohatera. `has_flag`: funkcja (flag: String) -> bool.
func is_due(has_flag: Callable) -> bool:
	return monster != null and FlagGate.new(trigger_flag, monster.defeat_flag).is_open(has_flag)


## Potwór wyskakuje obok bohatera i ląduje, bohater się do niego odwraca, ziemia się trzęsie, leci dialog;
## po tym trzeba zacząć walkę z `monster`.
func spring(hero: Hero) -> void:
	var footprint := Grid.centered_footprint(monster.footprint)
	var spot := AmbushSpot.find(hero.cell, hero.facing, footprint, _is_free.bind(hero))
	monster.appear_at(monster.home if spot == AmbushSpot.NONE else spot)
	hero.face(AmbushSpot.direction(hero.cell, monster.cell))
	await monster.land()  # spada z góry; ziemia trzęsie się przy lądowaniu
	await _shake(get_viewport().get_camera_2d())
	await DialogueService.play(dialogue)


## Po przegranej walce potwór znika i czeka na następną próbę wyjścia.
func retreat() -> void:
	if is_instance_valid(monster):
		monster.vanish()


func _is_free(c: Vector2i, hero: Hero) -> bool:
	if c == hero.cell or not Grid.is_walkable(get_tree(), monster.ground, monster.obstacles, c):
		return false
	for other: Monster in get_tree().get_nodes_in_group("monsters"):
		if other != monster and other.occupies(c):
			return false
	return true


func _shake(camera: Camera2D) -> void:
	if camera == null:
		return
	var start := camera.offset
	var tween := create_tween()  # Ambush działa też w pauzie (dziedziczy tryb mapy)
	for i in SHAKE_STEPS:
		var side := 1.0 if i % 2 == 0 else -1.0
		tween.tween_property(camera, "offset", start + Vector2(side * SHAKE_STRENGTH, 0), SHAKE_STEP_TIME)
	tween.tween_property(camera, "offset", start, SHAKE_STEP_TIME)
	await tween.finished
