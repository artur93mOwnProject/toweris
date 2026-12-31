extends TestCase
## Pamiątki: Amulet Tomy nie zajmuje miejsca Przypinki, a jego premia działa z plecaka. Stare zapisy z założonym
## amuletem wczytują się z tą samą premią i wolnym miejscem na Liść.

const CHARM := preload("res://data/items/toma_charm.tres")
const LEAF := preload("res://data/items/leaf_pin.tres")


func _party() -> Array[Battler]:
	return [Battler.new(SaveAssets.battler("hero")), Battler.new(SaveAssets.battler("asebi"))]


func _reload(source: Dictionary) -> SaveData:
	return SaveCodec.decode(JSON.parse_string(JSON.stringify(source)))


func test_charm_works_from_the_bag_for_the_first_hero_only() -> void:
	var party := _party()
	var before := [party[0].luck(), party[0].defense(), party[1].luck()]
	var bag := Inventory.new()
	bag.add(CHARM)
	bag.add(CHARM)
	Keepsakes.hand_out(party, bag)
	assert_eq([party[0].luck(), party[0].defense(), party[1].luck()], [before[0] + 1, before[1] + 1, before[2]], "dwa liczą się raz")
	bag.items.clear()
	Keepsakes.hand_out(party, bag)
	assert_eq(party[0].luck(), before[0])


func test_leaf_and_charm_add_up() -> void:
	var party := _party()
	var luck := party[0].luck()
	var bag := Inventory.new()
	bag.add(CHARM)
	bag.add(LEAF)
	assert_false(party[0].equipment.equip(CHARM, bag), "pamiątki się nie zakłada")
	assert_true(party[0].equipment.equip(LEAF, bag))
	Keepsakes.hand_out(party, bag)
	assert_eq(party[0].luck(), luck + 2)
	assert_eq(party[0].equipment.item_in(Item.Slot.BADGE), LEAF)


func test_old_save_with_worn_charm_keeps_it_as_a_keepsake() -> void:
	var source := SaveCodec.encode(SaveSamples.full())
	source.party[0].worn = ["axe", "toma_charm"]
	var data := _reload(source)
	assert_eq(data.inventory.count(CHARM), 1, "amulet w plecaku")
	assert_eq(data.party[0].equipment.item_in(Item.Slot.BADGE), null, "miejsce Przypinki wolne")
	assert_eq(data.party[0].equipment.weapon, SaveAssets.item("axe"))
	Keepsakes.hand_out(data.party, data.inventory)
	assert_eq(data.party[0].equipment.stat_bonus(&"luck_bonus"), 1, "premia zostaje")
	var again := _reload(SaveCodec.encode(data))
	assert_eq(again.inventory.count(CHARM), 1, "kolejny zapis go nie powiela")


func test_save_after_the_licence_comes_back() -> void:
	var data := SaveSamples.full()
	data.inventory.add(LEAF)
	data.inventory.add(CHARM)
	data.party[0].equipment.equip(LEAF, data.inventory)
	data.flags = {"licence_earned": true, "chapter_1_done": true}
	var back := _reload(SaveCodec.encode(data))
	assert_eq(back.party[0].equipment.item_in(Item.Slot.BADGE), LEAF)
	assert_false(back.inventory.has(LEAF))
	assert_true(back.inventory.has(CHARM))
	assert_true(back.flags.has("licence_earned"))


func test_format_stays_readable_for_the_older_game() -> void:
	assert_eq(SaveCodec.VERSION, 1, "starsza wersja gry odrzuca zapis z wyższym numerem")
	assert_translated("ITEM_KIND_KEEPSAKE")


func test_seen_monster_without_known_elements_comes_back() -> void:
	var data := SaveSamples.full()
	data.bestiary.see(SaveAssets.battler("wolf"))
	var back := _reload(SaveCodec.encode(data)).bestiary
	assert_true(back.monsters().has(SaveAssets.battler("wolf").resource_path))
	assert_eq(back.known_elements(SaveAssets.battler("wolf").resource_path), [])
