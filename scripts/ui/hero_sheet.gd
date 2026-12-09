class_name HeroSheet
extends RefCounted
## Treść karty postaci (zakładka Bohater): wiersze statystyk gotowe do wypisania. Kolejność
## wierszy tutaj = kolejność na karcie; widok tylko je rozmieszcza.


const ROWS_PER_COLUMN := 6  ## tyle wierszy daje base_rows i detail_rows


## Jeden wiersz karty: klucz tłumaczenia nazwy statystyki, wartość jako tekst i (dla pasków HP/SP)
## wypełnienie paska 0-1; -1 = bez paska.
class Row:
	var key: String
	var value: String
	var part: float

	func _init(row_key: String, row_value: String, row_part := -1.0) -> void:
		key = row_key
		value = row_value
		part = row_part


## HP i SP: bieżące/maksymalne z paskiem.
static func vital_rows(battler: Battler) -> Array[Row]:
	return [
		Row.new("STAT_HP", "%d/%d" % [battler.hp, battler.max_hp()], _part(battler.hp, battler.max_hp())),
		Row.new("STAT_SP", "%d/%d" % [battler.sp, battler.max_sp()], _part(battler.sp, battler.max_sp())),
	]


## Statystyki, które rosną z poziomem i ekwipunkiem (lewa kolumna karty).
static func base_rows(battler: Battler) -> Array[Row]:
	return [
		Row.new("STAT_ATTACK", str(battler.attack())),
		Row.new("STAT_DEFENSE", str(battler.defense())),
		Row.new("STAT_MAGIC_DEFENSE", str(battler.magic_defense())),
		Row.new("STAT_POWER", str(battler.power())),
		Row.new("STAT_SPEED", str(battler.speed())),
		Row.new("STAT_LUCK", str(battler.luck())),
	]


## Co statystyki dają w walce, według wzorów z DamageRules (prawa kolumna karty).
static func detail_rows(battler: Battler) -> Array[Row]:
	return [
		Row.new("STAT_DAMAGE", "%d-%d" % [battler.damage_min(), battler.damage_max()]),
		Row.new("STAT_DAMAGE_REDUCTION", _percent(DamageRules.reduction_percent(battler.defense()))),
		Row.new("STAT_MAGIC_REDUCTION", _percent(DamageRules.reduction_percent(battler.magic_defense()))),
		Row.new("STAT_SKILL_BONUS", "+" + _percent((DamageRules.power_multiplier(battler.power()) - 1.0) * 100.0)),
		Row.new("STAT_CRIT_CHANCE", _percent(DamageRules.crit_chance(battler.luck()))),
		Row.new("STAT_DODGE_CHANCE", _percent(DamageRules.dodge_chance(battler.luck()))),
	]


## Procent z dokładnością do 0.1; całkowity bez części po kropce (3.5%, 15%).
static func _percent(value: float) -> String:
	var tenths := roundi(value * 10.0)
	if tenths % 10 == 0:
		return "%d%%" % (tenths / 10)
	return "%.1f%%" % (tenths / 10.0)


static func _part(value: int, maximum: int) -> float:
	return float(value) / maximum if maximum > 0 else 0.0
