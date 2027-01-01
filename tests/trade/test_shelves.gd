extends TestCase
## Testy półek sklepu: na co dzielą się towary, kiedy są zakładki i co na nich leży.


func _offer(file: String) -> Offer:
	return ItemOffer.new(load("res://data/items/%s.tres" % file), 1, Inventory.new())


func _goods(files: Array[String]) -> Array[Offer]:
	var goods: Array[Offer] = []
	for file in files:
		goods.append(_offer(file))
	return goods


func test_goods_lie_on_their_shelves() -> void:
	assert_eq(_offer("axe").shelf(), Offer.Shelf.WEAPONS)
	assert_eq(_offer("wooden_shield").shelf(), Offer.Shelf.WEAR)
	assert_eq(_offer("potion").shelf(), Offer.Shelf.SUPPLIES)


func test_tabs_only_for_mixed_goods() -> void:
	var none := Shelves.tabs(_goods(["potion", "throwing_stone"]))
	assert_true(none.is_empty())
	assert_true(none.is_typed(), "okno sklepu przypisuje to do Array[Offer.Shelf]")
	assert_eq(Shelves.tabs(_goods(["potion", "axe"])), [Offer.Shelf.ALL, Offer.Shelf.WEAPONS, Offer.Shelf.SUPPLIES] as Array[Offer.Shelf])


func test_teacher_has_no_tabs() -> void:
	var hero := Battler.new(load("res://data/battlers/hero.tres"))
	var lessons: Array[Offer] = load("res://data/traders/erabara_hunter.tres").offers([hero] as Array[Battler], Inventory.new())
	assert_true(Shelves.tabs(lessons).is_empty())


func test_shelf_shows_only_its_goods() -> void:
	var goods := _goods(["potion", "axe", "throwing_stone"])
	assert_eq(Shelves.on(goods, Offer.Shelf.ALL).size(), 3)
	assert_eq(Shelves.on(goods, Offer.Shelf.SUPPLIES), [goods[0], goods[2]] as Array[Offer])


func test_shelf_names_are_translated() -> void:
	for key: String in Shelves.TITLES.values():
		assert_translated(key)
	assert_translated("TRADE_HINT_TABS")
