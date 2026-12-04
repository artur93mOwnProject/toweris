---
name: godot-check
description: Sprawdza projekt Godot (headless) – importuje zasoby, wyłapuje błędy parsowania GDScript i błędy ładowania scen, uruchamia testy jednostkowe, bez otwierania edytora. Używaj po każdej zmianie w scripts/, scenes/ lub assets/, przed podaniem komend git.
---

# /godot-check: szybki test projektu bez edytora

Godot: `/opt/homebrew/bin/godot` (4.7). Uruchamiaj z katalogu głównego projektu.

## Kroki
1. **Import zasobów i ogólny przebieg** (wyłapuje zepsute .tscn/.tres, brakujące pliki, błędy parsowania skryptów ładowanych przez sceny):
   ```bash
   godot --headless --path . --import 2>&1 | grep -iE 'error|warning|failed' | head -n 50; echo "import done"
   ```
2. **Każdy skrypt osobno** (błędy składni i typów w GDScript):
   ```bash
   find scripts tools -name '*.gd' -print0 | while IFS= read -r -d '' f; do out=$(godot --headless --path . --check-only --script "$f" 2>&1); echo "$out" | grep -qiE 'error|parse' && { echo "== $f"; echo "$out" | grep -iE 'error|warning' ; }; done; echo "check done"
   ```
3. **Uruchomienie głównej sceny na chwilę** (tylko jeśli w `project.godot` jest `run/main_scene`) – łapie błędy w `_ready()`:
   ```bash
   godot --headless --path . --quit-after 120 2>&1 | grep -iE 'error|warning|script' | head -n 50
   ```
4. **Testy jednostkowe** (logika gry, szczegóły w skillu `/testy`):
   ```bash
   godot --headless --path . --script res://tools/run_tests.gd > "<scratchpad>/tests.txt" 2>&1; echo "exit=$?"; grep -E 'FAIL|ERROR|SCRIPT|Testy' "<scratchpad>/tests.txt"
   ```

## Raport
- Jeśli czysto: jedno zdanie „Godot: brak błędów” (+ ile skryptów sprawdzono i ile testów przeszło).
- Jeśli są błędy: lista `plik:linia – opis` po polsku, potem propozycja poprawki. Napraw tylko to, o co chodzi w bieżącym zadaniu; resztę zgłoś.
- Krok 2 sprawdza skrypty pojedynczo i nie zna autoloadów: `Identifier not found: Game` (albo inny autoload, np. `DialogueService`) to fałszywy alarm, jeśli krok 3 (uruchomienie sceny) jest czysty.
- Ignoruj szum: ostrzeżenia o braku audio/GPU w trybie headless, komunikaty o imporcie.
- Nie commituj; folder `.godot/` jest w `.gitignore`.
