class_name DemoEndScreen
extends IntroScreen
## Zakończenie dema (po rozdaniu Kart, ChapterEnding): kadry jak w intro, plansza „Koniec dema”, napisy końcowe i powrót
## do ekranu tytułowego.
## Zapis gry powstaje przed nim, więc „Kontynuuj” wraca przed Drzwi Hanataki.

const CARD_TITLE := "DEMO_END"

@export var credits: Credits
@export_file("*.tscn") var title_scene := ""


func _on_finished() -> void:
	_hide_slides()
	var card := ChapterCard.new()
	add_child(card)
	await card.play(CARD_TITLE)
	var view := CreditsView.new()
	add_child(view)
	view.play(credits)
	await view.finished
	Game.play_scene(title_scene)
