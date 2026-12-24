class_name SaveSamples
extends RefCounted
## Przykładowy zapis do testów: każdy element stanu ma wartość inną niż na starcie gry.


static func full() -> SaveData:
	var data := SaveData.new()
	data.saved_at = 1766500000.25
	data.map = "res://scenes/world/village.tscn"
	data.cell = Vector2i(12, 27)
	data.facing = Vector2i.LEFT
	data.party.append(hero())
	for id in ["potion", "firewood", "potion"]:
		data.inventory.add(SaveAssets.item(id))
	data.wallet.add(37)
	data.flags = {"forest_guard_1_defeated": true, "forest_log_1_chopped": true}
	data.bestiary.reveal(SaveAssets.battler("mushroom"), Element.Kind.FIRE)
	data.bestiary.reveal(SaveAssets.battler("mushroom"), Element.Kind.WATER)
	data.world_visits = [Vector2i(56, 70), Vector2i(3, 4)]
	return data


## Bohater na 2. poziomie, ranny, z siekierą; Cleave (ranga 2) w drugim miejscu, Mend i Ember Slash poza kwiatem.
static func hero() -> Battler:
	var hero := Battler.new(SaveAssets.battler("hero"))
	hero.gain_xp(12)
	hero.bloom_stage = 1
	hero.skill_points = 4
	var cleave := SaveAssets.skill("cleave")
	var mend := SaveAssets.skill("mend")
	hero.learn(mend)
	hero.learn(cleave)
	hero.skills.place(mend.petal, 0, 0, null, 1)
	hero.skills.place(cleave.petal, 1, 1, cleave, 1)
	var ember := SaveAssets.skill("ember_slash")
	hero.learn(ember)
	hero.skills.place(ember.petal, 0, 0, null, 1)
	hero.skills.raise(cleave)
	hero.skills.raise(cleave)
	var hands := Inventory.new()
	hands.add(SaveAssets.item("axe"))
	hero.equipment.equip(SaveAssets.item("axe"), hands)
	hero.hp = 3
	hero.sp = 2
	return hero
