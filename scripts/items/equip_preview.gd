class_name EquipPreview
extends RefCounted
## Podgląd zmiany ekwipunku (zakładka Ekwipunek): statystyki postaci teraz i po założeniu innej rzeczy
## w danym miejscu (null = po zdjęciu). Liczy różnicę premii starej i nowej rzeczy, nic nie zakłada.


## Jeden wiersz podglądu: klucz tłumaczenia statystyki, wartość teraz i po zmianie (tekst)
## oraz kierunek zmiany: 1 lepiej, -1 gorzej, 0 bez zmian.
class Row:
	var key: String
	var before: String
	var after: String
	var change: int

	func _init(row_key: String, now: int, later: int, now_text := "", later_text := "") -> void:
		key = row_key
		before = now_text if now_text else str(now)
		after = later_text if later_text else str(later)
		change = signi(later - now)


## Statystyki z ekwipunku (jak na karcie Bohatera) i obrażenia ciosu, z `candidate` w miejscu `slot`.
static func rows(battler: Battler, slot: Item.Slot, candidate: Item) -> Array[Row]:
	var worn := battler.equipment.item_in(slot)
	var attack_change := _bonus(candidate, &"attack_bonus") - _bonus(worn, &"attack_bonus")
	var result: Array[Row] = [
		Row.new("STAT_ATTACK", battler.attack(), battler.attack() + attack_change),
		_row("STAT_DEFENSE", battler.defense(), worn, candidate, &"defense_bonus"),
		_row("STAT_MAGIC_DEFENSE", battler.magic_defense(), worn, candidate, &"magic_defense_bonus"),
		_row("STAT_POWER", battler.power(), worn, candidate, &"power_bonus"),
		_row("STAT_SPEED", battler.speed(), worn, candidate, &"speed_bonus"),
		_row("STAT_LUCK", battler.luck(), worn, candidate, &"luck_bonus"),
	]
	var low := battler.damage_min()
	var high := battler.damage_max()
	result.append(Row.new("STAT_DAMAGE", low, low + attack_change, "%d-%d" % [low, high],
		"%d-%d" % [low + attack_change, high + attack_change]))
	return result


static func _row(key: String, now: int, worn: Item, candidate: Item, property: StringName) -> Row:
	return Row.new(key, now, now + _bonus(candidate, property) - _bonus(worn, property))


static func _bonus(item: Item, property: StringName) -> int:
	return int(item.get(property)) if item else 0
