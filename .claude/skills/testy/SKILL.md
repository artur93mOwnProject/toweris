---
name: testy
description: Pisze i uruchamia testy jednostkowe logiki gry Toweris (własny lekki runner w tools/run_tests.gd, testy w tests/). Używaj przy każdej nowej lub zmienianej logice (walka, PD, dialogi, przedmioty, zadania), przy naprawie błędu (najpierw test, który go pokazuje) i gdy projektant prosi o testy.
---

# /testy: testy jednostkowe logiki gry

Runner: `tools/run_tests.gd` (bez zewnętrznych dodatków). Klasa bazowa: `tests/test_case.gd` (`TestCase`).

## Co testujemy
- **Logikę bez węzłów:** klasy `RefCounted`/`Resource` (np. `Battler`, `DialogueRunner`, `Typewriter`).
  Jeśli coś trudno przetestować, bo siedzi w węźle/scenie, to znak, że logikę trzeba wydzielić do osobnej klasy.
- Przypadki brzegowe: zero, maksimum, pusta lista, kilka awansów naraz, koniec dialogu itd.
- Widoku (okienka, animacje, kamera) nie testujemy tutaj: od tego jest `/zagraj-test`.
- Naprawa błędu: najpierw test, który pokazuje błąd (czerwony), potem poprawka (zielony).

## Jak pisać
- Plik `tests/<obszar>/test_<klasa>.gd`, np. `tests/battle/test_battler.gd` (lustro katalogu `scripts/`).
- `extends TestCase`; każda metoda testu zaczyna się od `test_` i ma nazwę opisującą zachowanie:
  `test_gain_xp_can_level_up_twice()`.
- Opcjonalnie `before_each()`: świeży stan przed każdym testem (runner tworzy też nową instancję klasy na każdy test);
  `after_each()`: sprzątanie, np. `obiekt = null`, gdy sygnały obiektu są podpięte pod lambdy testu (inaczej wyciek „resources still in use at exit”).
- Asercje: `assert_eq(actual, expected)`, `assert_ne`, `assert_true`, `assert_false`, `assert_almost(a, b, eps)`.
  Ostatni argument to opcjonalny opis.
- Dane testowe twórz w kodzie (np. `BattlerStats.new()` z ustawionymi polami), nie ładuj `.tres` z gry,
  chyba że test sprawdza właśnie ten plik danych.
- Losowość: przekazuj `RandomNumberGenerator` z ustawionym `seed` albo testuj zakres.
- Jeden test = jedno zachowanie; schemat: przygotuj → wykonaj → sprawdź.

## Uruchomienie
```bash
godot --headless --path . --script res://tools/run_tests.gd > "<scratchpad>/tests.txt" 2>&1; echo "exit=$?"; cat "<scratchpad>/tests.txt" | grep -E 'PASS|FAIL|ERROR|SCRIPT|Testy'
```
Opcjonalny filtr (fragment ścieżki pliku): `--script res://tools/run_tests.gd -- dialogue`.
Kod wyjścia 0 = wszystkie testy przeszły. Nowy plik z `class_name` wymaga najpierw importu (`/godot-check` krok 1).

## Raport
- „Testy: N/N przeszło” albo lista `FAIL plik::test – komunikat` i co z tym robimy.
