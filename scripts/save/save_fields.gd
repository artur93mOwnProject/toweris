class_name SaveFields
extends RefCounted
## Odczyt pól ze słownika z pliku zapisu ze sprawdzaniem typów i zakresów. Pierwszy błąd (brak pola,
## zły typ) ustawia `failed`; wtedy cały zapis jest uszkodzony i nic z niego nie trafia do gry.

const MAX_NUMBER := 1_000_000_000

var failed := false

var _source: Dictionary


func _init(source: Variant) -> void:
	if source is Dictionary:
		_source = source
	else:
		failed = true


## Liczba całkowita (JSON oddaje liczby jako ułamkowe) przycięta do zakresu.
func whole(key: String, from := 0, to := MAX_NUMBER) -> int:
	var value: Variant = _source.get(key)
	if not is_number(value):
		failed = true
		return from
	return clampi(int(clampf(value, -MAX_NUMBER, MAX_NUMBER)), from, to)


func number(key: String) -> float:
	var value: Variant = _source.get(key)
	if not is_number(value):
		failed = true
		return 0.0
	return value


func text(key: String) -> String:
	var value: Variant = _source.get(key)
	if not value is String:
		failed = true
		return ""
	return value


func list(key: String) -> Array:
	var value: Variant = _source.get(key)
	if not value is Array:
		failed = true
		return []
	return value


## Lista samych napisów.
func texts(key: String) -> Array[String]:
	var result: Array[String] = []
	for value: Variant in list(key):
		if value is String:
			result.append(value)
		else:
			failed = true
	return result


func table(key: String) -> Dictionary:
	var value: Variant = _source.get(key)
	if not value is Dictionary:
		failed = true
		return {}
	return value


func cell(key: String) -> Vector2i:
	return to_cell(_source.get(key))


## Kratka zapisana jako [x, y].
func to_cell(value: Variant) -> Vector2i:
	if not (value is Array and value.size() == 2 and is_number(value[0]) and is_number(value[1])):
		failed = true
		return Vector2i.ZERO
	return Vector2i(int(clampf(value[0], -MAX_NUMBER, MAX_NUMBER)), int(clampf(value[1], -MAX_NUMBER, MAX_NUMBER)))


static func is_number(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(value)
