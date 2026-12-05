extends TestCase
## Testy wspólnego wyglądu UI: wypełnienie pasków HP/SP w całych pikselach i w granicach paska.


func test_bar_fill_is_whole_pixels() -> void:
	assert_eq(UiStyle.bar_fill(70.0, 0.5), 35)
	assert_eq(UiStyle.bar_fill(36.0, 1.0 / 3.0), 12)


func test_bar_fill_stays_inside_the_bar() -> void:
	assert_eq(UiStyle.bar_fill(36.0, -0.2), 0, "ujemne HP nie rysuje w lewo")
	assert_eq(UiStyle.bar_fill(36.0, 1.5), 36, "nadmiar nie wychodzi za pasek")
