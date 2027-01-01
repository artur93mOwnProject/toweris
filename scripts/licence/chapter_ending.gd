class_name ChapterEnding
extends StagedScene
## Cichy koniec rozdziału po rozdaniu Kart: bohater i Asebi zostają sami przed drzwiami, przechodzi Torika, która sama
## rusza szukać Suzu, a na próg spada czerwony płatek. Potem plansza końca rozdziału, zapis gry i zakończenie dema.

const DONE := "chapter_1_done"
const DEMO_END := "res://scenes/intro/demo_end.tscn"
const TITLE := "CHAPTER_END_LEAF"
const SAY := "res://data/dialogues/door3_%s.tres"
const TORIKA := preload("res://scenes/world/npcs/wakaba_torika.tscn")
const PETAL := preload("res://assets/objects/camp/red_petal.png")
const PARTNER := "DoorAsebi"
const HERO_SPOT := Vector2i(15, 13)
const PARTNER_SPOT := Vector2i(17, 13)
const ENTRY := Vector2i(16, 24)
const TORIKA_SPOT := Vector2i(16, 15)
const VIEW_DOOR := Vector2(264, 135)
const VIEW_TALK := Vector2(264, 206)
const PAN_TIME := 1.8
const SILENCE := 1.6
const PETAL_FROM := Vector2(292, 96)
const PETAL_TO := Vector2(264, 220)  ## między nimi, na progu
const PETAL_TIME := 3.4
const PETAL_LAYER := 5
const PETAL_SWAY := 11.0
const PETAL_SWINGS := 2.5


## `camera` trzyma już poprzednia scenka, więc obraz nie skacze.
func begin(camera: CameraDirector) -> void:
	await perform(_play.bind(camera))
	SaveService.autosave(get_parent().scene_file_path, hero().cell, Vector2i.UP)  # „Kontynuuj” wraca przed drzwi
	Game.play_scene(DEMO_END)


func _play(camera: CameraDirector) -> void:
	var partner := get_parent().get_node(PARTNER) as Townsperson
	await together([camera.move_to.bind(VIEW_DOOR, PAN_TIME), lead_hero.bind(HERO_SPOT, Vector2i.UP),
			send.bind(partner, PARTNER_SPOT, Vector2i.UP)] as Array[Callable])
	await wait(SILENCE)
	await camera.move_to(VIEW_TALK)
	await _say("quiet")
	await _torika_passes(partner)
	hero().stand(Vector2i.UP)
	partner.face(Vector2i.UP)
	await wait(SILENCE)
	await _petal_falls()
	await _say("petal")
	await camera.move_to(VIEW_DOOR, PAN_TIME)
	await wait(SILENCE)
	Game.set_flag(DONE)
	var card := ChapterCard.new()
	add_child(card)
	await card.play(TITLE)
	await camera.move_to(hero().global_position)
	camera.release()


func _torika_passes(partner: Townsperson) -> void:
	var torika := TORIKA.instantiate() as Townsperson
	torika.appears_with = ""
	torika.leaves_with = ""
	torika.talk = null
	torika.position = Grid.to_position(ENTRY)
	get_parent().add_child(torika)
	torika.set_staged(true)
	await torika.go_to(TORIKA_SPOT)
	torika.face(Vector2i.UP)
	hero().stand(Vector2i.DOWN)
	partner.face(Vector2i.DOWN)
	await _say("torika")
	await torika.go_to(ENTRY)
	await torika.leave(Vector2i.DOWN)


## Płatek opada, kołysząc się na boki, i zostaje na progu.
func _petal_falls() -> void:
	var petal := Sprite2D.new()
	petal.name = "RedPetal"
	petal.texture = PETAL
	petal.process_mode = Node.PROCESS_MODE_ALWAYS
	petal.position = PETAL_FROM
	petal.z_index = PETAL_LAYER
	get_parent().add_child(petal)
	var tween := petal.create_tween()
	tween.tween_method(func(t: float) -> void:
		var sway := sin(t * TAU * PETAL_SWINGS) * PETAL_SWAY * (1.0 - t)
		petal.position = (PETAL_FROM.lerp(PETAL_TO, t) + Vector2(sway, 0)).round(), 0.0, 1.0, PETAL_TIME)
	await tween.finished


func _say(part: String) -> void:
	await DialogueService.play(load(SAY % part))
