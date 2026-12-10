extends TestCase
## Testy zakładek menu: przechodzenie Q/E i skrót M do mapy.


func test_starts_on_hero_by_default() -> void:
	assert_eq(MenuTabs.new().current, MenuTabs.Tab.HERO)


func test_can_start_on_map() -> void:
	assert_eq(MenuTabs.new(MenuTabs.Tab.MAP).current, MenuTabs.Tab.MAP)


func test_step_moves_to_neighbour() -> void:
	var tabs := MenuTabs.new()
	tabs.step(1)
	assert_eq(tabs.current, MenuTabs.Tab.EQUIPMENT, "Ekwipunek zaraz po Bohaterze")
	tabs.step(-1)
	assert_eq(tabs.current, MenuTabs.Tab.HERO)


func test_step_wraps_at_both_ends() -> void:
	var tabs := MenuTabs.new()
	tabs.step(-1)
	assert_eq(tabs.current, MenuTabs.Tab.SYSTEM, "z pierwszej w lewo na ostatnią")
	tabs.step(1)
	assert_eq(tabs.current, MenuTabs.Tab.HERO, "z ostatniej w prawo na pierwszą")


func test_map_key_jumps_to_map() -> void:
	var tabs := MenuTabs.new(MenuTabs.Tab.BAG)
	assert_true(tabs.press_map())
	assert_eq(tabs.current, MenuTabs.Tab.MAP)


func test_map_key_on_map_asks_to_close() -> void:
	assert_false(MenuTabs.new(MenuTabs.Tab.MAP).press_map())
