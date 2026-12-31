class_name BattlerCodec
extends RefCounted
## Bohater drużyny w zapisie gry: poziom, PD, HP, SP, umiejętności z rangami i miejscami w kwiecie, ekwipunek.
## Stanu samej walki (Crux, obrona, wzmocnienia) nie ma w zapisie, bo w walce nie da się zapisać gry.

const MAX_LEVEL := 999
const MAX_SIDE := 1  ## najwyższy numer miejsca na pierścieniu w zapisie


static func encode(hero: Battler) -> Dictionary:
	var skills: Array[Dictionary] = []
	for skill in hero.skills.known:
		var id := SaveAssets.id_of(skill, SaveAssets.SKILLS)
		if not id.is_empty():
			var place := _place_of(skill, hero.skills)
			skills.append({"id": id, "rank": hero.skills.rank(skill), "ring": place.x, "side": place.y})
	var worn: Array[String] = []
	for slot in Equipment.SLOTS:
		if hero.equipment.item_in(slot):
			worn.append(SaveAssets.id_of(hero.equipment.item_in(slot), SaveAssets.ITEMS))
	return {
		"stats": SaveAssets.id_of(hero.stats, SaveAssets.BATTLERS),
		"level": hero.level,
		"xp": hero.xp,
		"hp": hero.hp,
		"sp": hero.sp,
		"skill_points": hero.skill_points,
		"bloom_stage": hero.bloom_stage,
		"skills": skills,
		"worn": worn,
	}


## Bohater z zapisu; null, gdy dane są uszkodzone. Nieznane umiejętności i rzeczy są pomijane, a rzeczy, których już się
## nie zakłada (Amulet Tomy był kiedyś przypinką), trafiają do plecaka `bag`.
static func decode(source: Variant, bag := Inventory.new()) -> Battler:
	var fields := SaveFields.new(source)
	var stats := SaveAssets.battler(fields.text("stats"))
	if stats == null:
		return null
	var hero := Battler.new(stats)
	hero.level = fields.whole("level", 1, MAX_LEVEL)
	hero.xp = fields.whole("xp")
	hero.skill_points = fields.whole("skill_points")
	hero.bloom_stage = fields.whole("bloom_stage", 0, SkillLoadout.STAGES - 1)
	for entry: Variant in fields.list("skills"):
		if not _add_skill(hero, SaveFields.new(entry)):
			return null
	hero.learn_innate()  # zapis sprzed ich dodania
	for id in fields.texts("worn"):
		_wear(hero, SaveAssets.item(id), bag)
	hero.hp = fields.whole("hp", 0, hero.max_hp())
	hero.sp = fields.whole("sp", 0, hero.max_sp())
	return null if fields.failed else hero


## Bez SkillLoadout.learn(), które samo zajęłoby miejsce celowo zostawione przez gracza puste.
static func _add_skill(hero: Battler, fields: SaveFields) -> bool:
	var id := fields.text("id")
	var rank := fields.whole("rank", 0, SkillLoadout.MAX_RANK)
	var ring := fields.whole("ring", -1, SkillLoadout.STAGES)
	var side := fields.whole("side", -1, MAX_SIDE)
	if fields.failed:
		return false
	var skill := SaveAssets.skill(id)
	if skill == null or hero.skills.known.has(skill):
		return true
	hero.skills.known.append(skill)
	for i in rank:
		hero.skills.raise(skill)
	if ring >= 0 and ring < SkillLoadout.STAGES:  # starsze zapisy miały na ostatnim pierścieniu dwa miejsca
		side = mini(side, SkillLoadout.RING_SLOTS[ring] - 1)
	if ring >= 0 and side >= 0 and hero.skills.at(skill.petal, ring, side) == null:  # w zepsutym zapisie nikogo nie wypycha
		hero.skills.place(skill.petal, ring, side, skill, hero.bloom_stage)
	return true


static func _wear(hero: Battler, item: Item, bag: Inventory) -> void:
	if item == null:
		return
	if not item.is_equippable():
		bag.add(item)
		return
	var hands := Inventory.new()  # equip() bierze rzecz z plecaka
	hands.add(item)
	hero.equipment.equip(item, hands)


## Miejsce umiejętności w kwiecie jako (pierścień, strona); (-1, -1) = nie ma jej w kwiecie.
static func _place_of(skill: Skill, loadout: SkillLoadout) -> Vector2i:
	for ring in SkillLoadout.STAGES:
		for side in SkillLoadout.RING_SLOTS[ring]:
			if loadout.at(skill.petal, ring, side) == skill:
				return Vector2i(ring, side)
	return Vector2i(-1, -1)
