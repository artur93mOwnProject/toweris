extends Node
## Autoload „DialogueService”: pokazuje dialog z dowolnego miejsca gry i zatrzymuje świat,
## dopóki gracz go nie przeczyta.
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
	add_child(box)
	box.play(dialogue)
	await box.finished
	tree.paused = was_paused
	is_playing = false
	ended.emit(dialogue)
