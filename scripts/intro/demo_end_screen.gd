class_name DemoEndScreen
extends IntroScreen
## Zakończenie dema (po rozdaniu Kart, ChapterEnding): kadry jak w intro, komora Higana (HiganCellar), plansza
## „Koniec dema”, prośba o komentarz (FeedbackCard), napisy końcowe i powrót do ekranu tytułowego.
## Zapis gry powstaje przed nim, więc „Kontynuuj” wraca przed Drzwi Hanataki.

const CARD_TITLE := "DEMO_END"

@export var credits: Credits
@export_file("*.tscn") var title_scene := ""
@export var feedback_url := ""  ## strona dema na itch.io; pusta, dopóki nieopublikowana


func _on_finished() -> void:
	_hide_slides()
	var cellar := HiganCellar.new()
	add_child(cellar)
	await cellar.play()
	cellar.queue_free()
	var card := ChapterCard.new()
	add_child(card)
	await card.play(CARD_TITLE)
	card.queue_free()  # leży na warstwie nad wszystkim
	var feedback := FeedbackCard.new(feedback_url)
	add_child(feedback)
	await feedback.closed
	feedback.queue_free()
	var view := CreditsView.new()
	add_child(view)
	view.play(credits)
	await view.finished
	Game.play_scene(title_scene)
