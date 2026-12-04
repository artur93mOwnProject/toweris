extends TestCase
## Test położenia okna dialogu: u góry, gdy okno na dole zasłoniłoby bohatera.


func test_hero_in_upper_part_keeps_box_at_bottom() -> void:
	assert_false(DialogueBox.covers_bottom(135.0), "środek ekranu")
	assert_false(DialogueBox.covers_bottom(DialogueBox.SCREEN.y - DialogueBox.MARGIN - DialogueBox.BOX_HEIGHT), "tuż nad oknem")


func test_hero_behind_bottom_box_moves_it_up() -> void:
	assert_true(DialogueBox.covers_bottom(DialogueBox.SCREEN.y - 8.0), "bohater przy dolnej krawędzi")
