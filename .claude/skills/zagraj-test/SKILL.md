---
name: zagraj-test
description: Uruchamia grę z symulowanymi klawiszami według scenariusza (chodzenie, czekanie, sprawdzenie pozycji), robi zrzuty ekranu i ogląda je. Używaj po zmianach w ruchu, mapach, kolizjach, kamerze i wszystkim, co widać na ekranie, zanim powiesz projektantowi, że działa.
---

# /zagraj-test: zagraj za projektanta i pokaż, jak to wygląda

Silnik testu: `tools/play_test.gd` (opis komend w nagłówku pliku). Najpierw zawsze `/godot-check`.

## Kroki
1. Ułóż scenariusz pod to, co sprawdzasz. Komendy oddzielone spacjami:
   - `up:N` `down:N` `left:N` `right:N` – trzymaj kierunek do N kroków (zatrzyma się, jeśli bohater utknie),
   - `wait:K` – K klatek,
   - `shot:nazwa` – zrzut ekranu,
   - `cell:x,y` – asercja pozycji bohatera (FAIL, jeśli stoi gdzie indziej).
   Przykład: `shot:start up:6 left:10 cell:14,17 shot:po_marszu`
2. Uruchom **z oknem** (bez `--headless`, bo zrzuty wymagają renderowania; okno samo się zamknie). Zrzuty zapisuj w scratchpadzie, nie w repo:
   ```bash
   timeout 90 godot --path . --script res://tools/play_test.gd -- "<scratchpad>/play" "<scenariusz>" > "<scratchpad>/play/log.txt" 2>&1; echo "exit=$?"; grep -E 'START|SHOT|kroki|cell|END|FAIL|ERROR' "<scratchpad>/play/log.txt"
   ```
   Wynik zapisuj do pliku, nie przez potok (`| grep`), bo potok buforuje wyjście i ukrywa kod wyjścia. Test ma własny bezpiecznik 60 s.
   Opcjonalnie 3. argument: ścieżka sceny (`res://scenes/...tscn`), domyślnie scena główna.
3. Przeczytaj wynik: linie z ruchem (`up:6: (21, 23) -> (21, 17), kroki 6/6`), `OK`/`FAIL` i kod wyjścia.
4. **Obejrzyj zrzuty** (Read na PNG; dla czytelności powiększ 2–3× filtrem NEAREST albo sklej kilka obok siebie). Sprawdź: czy bohater stoi tam, gdzie powinien, kolejność rysowania (czy coś go nie zasłania), kamerę, artefakty pikseli.
5. Najlepszy zrzut wyślij projektantowi (SendUserFile) z jednym zdaniem podpisu.

## Raport
- Scenariusz, wynik (OK/FAIL), co widać na zrzutach – krótko po polsku.
- Jeśli coś jest nie tak: najpierw sprawdź, czy to błąd gry, czy samego testu (np. za mało kroków, bohater wszedł w drzewo zgodnie z mapą).
- Gdy w grze pojawi się nowy rodzaj interakcji (np. klawisz akcji, walka), rozbuduj `tools/play_test.gd` o nową komendę i opisz ją tutaj.
