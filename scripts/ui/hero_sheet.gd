class_name HeroSheet
extends RefCounted
## Treść karty postaci (zakładka Bohater): wiersze statystyk gotowe do wypisania. Kolejność
## wierszy tutaj = kolejność na karcie; widok tylko je rozmieszcza.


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


## Statystyki walki: Atak, Obrażenia i obrony (lewa kolumna), potem Moc, Szybkość, Szczęście (prawa).
static func combat_rows(battler: Battler) -> Array[Row]:
	return [
		Row.new("STAT_ATTACK", str(battler.attack())),
		Row.new("STAT_DAMAGE", "%d-%d" % [battler.damage_min(), battler.damage_max()]),
		Row.new("STAT_DEFENSE", str(battler.defense())),
		Row.new("STAT_MAGIC_DEFENSE", str(battler.magic_defense())),
		Row.new("STAT_POWER", str(battler.power())),
		Row.new("STAT_SPEED", str(battler.speed())),
		Row.new("STAT_LUCK", str(battler.luck())),
	]


static func _part(value: int, maximum: int) -> float:
	return float(value) / maximum if maximum > 0 else 0.0
