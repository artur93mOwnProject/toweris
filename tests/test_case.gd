class_name TestCase
extends RefCounted
## Klasa bazowa testów jednostkowych. Runner (tools/run_tests.gd) tworzy nową instancję
## na każdy test i woła kolejno before_each(), metodę test_* i after_each(). Asercje zbierają błędy,
## zamiast przerywać test, więc jeden test może zgłosić kilka problemów.

const LOCALES := ["en", "pl"]

var failures := PackedStringArray()


## Wywoływana przed każdym testem; nadpisz, żeby przygotować świeży stan.
func before_each() -> void:
	pass


## Wywoływana po każdym teście; nadpisz, żeby posprzątać (np. zerwać cykle referencji z sygnałów).
func after_each() -> void:
	pass


func assert_eq(actual: Variant, expected: Variant, message := "") -> void:
	if not _same(actual, expected):
		_fail("oczekiwano %s, jest %s" % [_show(expected), _show(actual)], message)


func assert_ne(actual: Variant, unexpected: Variant, message := "") -> void:
	if _same(actual, unexpected):
		_fail("wartość nie powinna być %s" % _show(unexpected), message)


func assert_true(condition: bool, message := "") -> void:
	if not condition:
		_fail("oczekiwano true", message)


func assert_false(condition: bool, message := "") -> void:
	if condition:
		_fail("oczekiwano false", message)


func assert_almost(actual: float, expected: float, epsilon := 0.0001, message := "") -> void:
	if absf(actual - expected) > epsilon:
		_fail("oczekiwano %s (±%s), jest %s" % [expected, epsilon, actual], message)


## Klucz ma tekst we wszystkich językach gry (en, pl).
func assert_translated(key: String, context := "") -> void:
	for locale: String in LOCALES:
		var translation := TranslationServer.get_translation_object(locale)
		var found := translation != null and translation.get_message(key) != &""
		assert_true(found, "%sbrak klucza %s w języku %s" % ["" if context.is_empty() else context + ": ", key, locale])


func _same(a: Variant, b: Variant) -> bool:
	return typeof(a) == typeof(b) and a == b


func _show(value: Variant) -> String:
	return "\"%s\"" % value if value is String or value is StringName else str(value)


func _fail(reason: String, message: String) -> void:
	failures.append(reason if message.is_empty() else "%s: %s" % [message, reason])
