extends Node
## Autoload „DialogueService”: pokazuje dialog z dowolnego miejsca gry i zatrzymuje świat,
## dopóki gracz go nie przeczyta. W walce i gdy bohater stoi na dole ekranu okno pojawia się u góry,
## żeby nie zasłaniać okienek walki, bohatera ani tego, co dzieje się obok niego.
## Użycie: await DialogueService.play(dialogue)

signal started(dialogue: Dialogue)
signal ended(dialogue: Dialogue)

const BOX_SCENE := preload("res://scenes/ui/dialogue_box.tscn")

var is_playing := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## Wyświetla dialog i czeka na jego koniec. Pusty dialog albo dialog w trakcie innego nic nie robi.
func play(dialogue: Dialogue) -> void:
	if dialogue == null or dialogue.is_empty() or is_playing:
		return
	is_playing = true
	var tree := get_tree()
	var was_paused := tree.paused
	tree.paused = true
	started.emit(dialogue)
	var box: DialogueBox = BOX_SCENE.instantiate()
	box.at_top = tree.get_node_count_in_group("battles") > 0 or _hero_covered_by_bottom_box()
	box.chosen.connect(_on_chosen)
	add_child(box)
	box.play(dialogue)
	await box.finished
	tree.paused = was_paused
	is_playing = false
	ended.emit(dialogue)


## Odpowiedź gracza to flaga fabularna: czytają ją potem inne rozmowy.
func _on_chosen(choice: DialogueChoice) -> void:
	if not choice.flag.is_empty():
		Game.set_flag(choice.flag)


func _hero_covered_by_bottom_box() -> bool:
	var hero := get_tree().get_first_node_in_group("hero") as Node2D
	return hero != null and DialogueBox.covers_bottom(hero.get_global_transform_with_canvas().origin.y)
