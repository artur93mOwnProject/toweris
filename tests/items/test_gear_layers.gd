extends TestCase
## Testy warstw rzeczy na postaci w zakładce Ekwipunek (GearLayers): co widać i w jakiej kolejności.

var equipment: Equipment
var inventory: Inventory


func before_each() -> void:
	equipment = Equipment.new()
	inventory = Inventory.new()


func _worn(slot: Item.Slot, with_layer := true) -> Item:
	var item := Item.new()
	item.slot = slot
	if with_layer:
		item.worn_texture = PlaceholderTexture2D.new()
	inventory.add(item)
	equipment.equip(item, inventory)
	return item


func test_no_gear_gives_no_layers() -> void:
	assert_eq(GearLayers.layers(equipment).size(), 0)


func test_worn_weapon_shows_its_layer() -> void:
	var axe := _worn(Item.Slot.WEAPON)
	var layers := GearLayers.layers(equipment)
	assert_eq(layers.size(), 1)
	assert_eq(layers[0], axe.worn_texture)


func test_unequipped_item_disappears() -> void:
	_worn(Item.Slot.WEAPON)
	equipment.unequip(Item.Slot.WEAPON, inventory)
	assert_eq(GearLayers.layers(equipment).size(), 0)


func test_layers_follow_draw_order() -> void:
	var weapon := _worn(Item.Slot.WEAPON)
	var helmet := _worn(Item.Slot.HELMET)
	var boots := _worn(Item.Slot.BOOTS)
	var armor := _worn(Item.Slot.ARMOR)
	var layers := GearLayers.layers(equipment)
	var expected: Array[Texture2D] = [boots.worn_texture, armor.worn_texture, helmet.worn_texture,
		weapon.worn_texture]
	assert_eq(layers, expected)


func test_item_without_layer_is_skipped() -> void:
	_worn(Item.Slot.HELMET, false)
	var shield := _worn(Item.Slot.SHIELD)
	var layers := GearLayers.layers(equipment)
	assert_eq(layers.size(), 1)
	assert_eq(layers[0], shield.worn_texture)


func test_draw_order_covers_every_slot() -> void:
	for slot in Equipment.SLOTS:
		assert_true(GearLayers.DRAW_ORDER.has(slot))
