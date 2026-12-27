class_name DemoEndScreen
extends IntroScreen
## Zakończenie dema: kadry jak w intro, scenka w stolicy (CapitalScene), plansza „Koniec dema”, napisy końcowe i powrót do ekranu tytułowego.
## Zapis gry został na mapie (MapExit.is_ending), więc „Kontynuuj” wraca do Kohaku.

const CARD_TITLE := "DEMO_END"

@export var capital: PackedScene
@export var credits: Credits
@export_file("*.tscn") var title_scene := ""


func _on_finished() -> void:
	_hide_slides()
	var scene := capital.instantiate() as CapitalScene
	add_child(scene)
	await scene.play()
	scene.queue_free()
	var card := ChapterCard.new()
	add_child(card)
	await card.play(CARD_TITLE)
	var view := CreditsView.new()
	add_child(view)
	view.play(credits)
	await view.finished
	Game.play_scene(title_scene)
