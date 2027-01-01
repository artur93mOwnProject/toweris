class_name RoadMeeting
extends WalkAwayMoment
## Spotkanie z Higanem na trakcie do Wakaby: gdy bohater dojdzie do kolumny `spot.x` (każda droga na wschód ją
## przecina), Higan nadchodzi z tyłu, mija go bez słowa i odchodzi do stolicy. Raz w grze; flaga `sets_flag`
## ustawia się dopiero na końcu, więc przerwana scenka zagra jeszcze raz.
## `dialogue` to pierwsze słowa (tłum kandydatów), potem spotkanie, zbliżenie na dłoń i pożegnanie.

const CLOSE_UP := 3.0  ## całkowite, żeby piksele zostały równe
const CLOSE_UP_LIFT := Vector2(0, -20)  ## postacie niżej na ekranie, pod oknem dialogu
const BEAT := 0.6
const SIDES: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]  ## najpierw przed bohaterem: mija go i staje

@export var walker: PackedScene  ## Higan (Townsperson bez rozmów)
@export var entry := Vector2i.ZERO  ## stąd nadchodzi
@export var way_out := Vector2i.ZERO  ## kratka przed wschodnim przejściem
@export var meeting: Dialogue
@export var vein: Dialogue
@export var farewell: Dialogue


func is_due(hero_cell: Vector2i, has_flag: Callable) -> bool:
	return hero_cell.x >= spot.x and FlagGate.new(needs_flag, sets_flag).is_open(has_flag)


func play(hero: Hero) -> void:
	hero.release_keys()
	var stage := StagedScene.new()
	get_parent().add_child(stage)
	await stage.perform(_meet.bind(stage, hero))
	stage.queue_free()


func _meet(stage: StagedScene, hero: Hero) -> void:
	await DialogueService.play(dialogue)
	var higan := walker.instantiate() as Townsperson
	higan.position = Grid.to_position(entry)
	get_parent().add_child(higan)
	higan.set_staged(true)
	var beside := _beside(hero)
	await higan.go_to(beside)
	var look := beside - hero.cell
	hero.stand(look)
	higan.face(-look)
	await DialogueService.play(meeting)
	var camera := get_viewport().get_camera_2d()
	var director := CameraDirector.new(camera)
	var zoom := Vector2.ONE if camera == null else camera.zoom
	if camera:
		director.hold()
		camera.global_position = (Grid.to_position(hero.cell).lerp(Grid.to_position(beside), 0.5) + CLOSE_UP_LIFT).round()
		camera.zoom = zoom * CLOSE_UP  # cięcie bez przejazdu: ułamkowe powiększenie rozjechałoby piksele
	await stage.wait(BEAT)
	await DialogueService.play(vein)
	if camera:
		camera.zoom = zoom
		director.release()
	await higan.go_to(way_out)
	hero.stand(Vector2i.RIGHT)
	await higan.leave(Vector2i.RIGHT)
	await stage.wait(BEAT)
	await DialogueService.play(farewell)
	Game.set_flag(sets_flag)


## Wolna kratka obok bohatera: przed nim (widać oboje z boku), nad nim albo pod nim.
func _beside(hero: Hero) -> Vector2i:
	for side in SIDES:
		if hero.can_enter(hero.cell + side):
			return hero.cell + side
	return hero.cell + Vector2i.LEFT
