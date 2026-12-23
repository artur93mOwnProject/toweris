---
name: zagraj-test
description: Uruchamia grę z symulowanymi klawiszami według scenariusza (chodzenie, czekanie, sprawdzenie pozycji), robi zrzuty ekranu i ogląda je. Używaj po zmianach w ruchu, mapach, kolizjach, kamerze i wszystkim, co widać na ekranie, zanim powiesz projektantowi, że działa.
---

# /zagraj-test: zagraj za projektanta i pokaż, jak to wygląda

Silnik testu: `tools/play_test.gd` (opis komend w nagłówku pliku). Najpierw zawsze `/godot-check`.

## Zasada: testuj tylko to, co właśnie robimy
Nie przechodź gry od początku. Test zaczyna się jak najbliżej sprawdzanej rzeczy i kończy, gdy ją sprawdzi:
- **start:x,y** – postaw bohatera od razu obok testowanego miejsca (np. przy nowym potworze, przy wyjściu), zamiast iść tam z punktu startu,
- **3. argument: scena** – jeśli element ma własną scenę (np. ekran walki), uruchom tylko ją, nie całą mapę,
- krótki scenariusz: 1–3 ruchy, jedna asercja `cell`, 1–2 zrzuty. Wcześniejsze elementy były już przetestowane, gdy je robiliśmy; testuj je ponownie tylko, gdy zmiana mogła je zepsuć (np. zmiana w `hero.gd` → szybki test chodzenia).

## Kroki
1. Ułóż scenariusz pod to, co sprawdzasz. Komendy oddzielone spacjami:
   - `start:x,y` – przenieś bohatera na kratkę (zwykle pierwsza komenda),
   - `up:N` `down:N` `left:N` `right:N` – trzymaj kierunek do N kroków (zatrzyma się, jeśli bohater utknie),
   - `wait:K` – K klatek,
   - `shot:nazwa` – zrzut ekranu,
   - `hold:move_right` … `release:move_right` – trzymaj / puść klawisz na stałe; razem z `film:nazwa,1000` (nagranie 1000 ms jako klatki 60 kl./s) do oglądania płynności ruchu i animacji (sklej klatki w GIF),
   - `overview:nazwa` – zrzut całej mapy naraz (dobry do pokazania projektantowi nowej mapy),
   - `cell:x,y` – asercja pozycji bohatera (FAIL, jeśli stoi gdzie indziej),
   - `still` – potwory przestają krążyć (używaj, gdy test ma być powtarzalny),
   - `monsters:N` – asercja liczby potworów na mapie,
   - `log` – wypisz pozycje potworów i HP drużyny,
   - `accept` – naciśnij Enter raz (np. wybór komendy w walce),
   - `fight` – w trwającej walce naciskaj Enter (płatek Ataku), aż walka się skończy (na potwora w pancerzu sam używa pierwszej umiejętności, jeśli może); umiejętność w walce: `press:move_right accept accept` (Umiejętności → pierwsza umiejętność z listy); żeby nagrać cios, daj `accept film:nazwa,ms` (sam `fight` blokuje kolejne komendy aż do końca walki),
   - `flee` – w trwającej walce przytrzymuj Q+E (ucieczka nie ma płatka), aż walka się skończy (ucieczka jest losowa, więc próbuje do skutku; nie działa przy zasadzce i bossie). Pierwsza walka w grze zaczyna się podpowiedzią: przed `flee`/`fight` daj `see:turn-based dialog`,
   - `press:akcja` – naciśnij raz dowolną akcję, np. `press:ui_cancel` (Esc = menu ekwipunku), `press:move_down` (ruch kursora w menu),
   - `flag:nazwa` – ustaw flagę fabularną, `give:firewood` – daj przedmiot do plecaka, `equip:axe` – daj i załóż przedmiot z `data/items/`, `learn:cleave` – naucz bohatera umiejętności z `data/skills/`, `skills:9` – naucz 9 testowych umiejętności (bohater dostaje etap rozkwitu: 8 miejsc w płatku; same trafiają w wolne miejsca kwiatu i do walki, zmiana w kwiecie: Esc → Bloom, Enter na miejscu), `points:6` – daj bohaterowi punkty rozwoju (kwiat umiejętności: Esc → Bloom), `crux:100` – ustaw pasek Crux bohatera (tylko w trwającej walce, przed otwarciem kwiatu, np. po `see:appears`), `xp:10` – daj bohaterowi PD (10 = 2. poziom), `hp:1` – ustaw HP bohatera (test przegranej) (test od środka fabuły; flaga ustawiona już po wejściu na mapę nie usuwa potworów ani obiektów, które sprawdzają ją przy starcie mapy, np. pokonanego strażnika),
   - `accept` przed postacią (bohater obok niej, patrzy na nią, np. `start:2,2 left:1`) = rozmowa z NPC,
   - `dialog` – naciskaj Enter, aż trwający dialog się skończy (dialog zatrzymuje świat, więc bez tego ruch nie działa),
   **Scena główna to ekran tytułowy** (bez zapisu `accept` = Nowa gra → intro; z zapisem `accept` = Kontynuuj → `map:nazwa`),
   potem intro (bez bohatera; `accept` = następny kadr, komendy ruchu dają FAIL).
   Próby zapisują grę w `user://saves_test`, czyszczonym na starcie; `keep` jako pierwsza komenda zostawia zapis z poprzedniej
   próby (test wczytania: dwa uruchomienia po kolei, nigdy dwa naraz, bo dzielą ten katalog). Mapę testuj, podając ją jako 3. argument
   (np. `res://scenes/world/home.tscn`, `res://scenes/world/hero_room.tscn`); całe intro z ekranu tytułowego: `accept` (Nowa gra), potem `accept`… → `dialog` (mama) → `map:hero_room` (bohater przy łóżku, 5,6),
   - `map:forest_1` – czekaj, aż gra przejdzie na inną mapę (ścieżka sceny zawiera tekst) i ekran się rozjaśni; test sam podpina się pod nową scenę,
   - `until:tekst` – naciskaj Enter, aż na ekranie pojawi się napis z tym tekstem (np. `until:level shot:awans`; gra jest po angielsku). Do zrzutów chwil w walce używaj tego zamiast `wait`, bo klatki bez vsync lecą szybciej niż 60/s.
   - `see:tekst` – jak `until`, ale bez naciskania Enter: czekaj, aż napis się pojawi (np. `see:Attack` przed wyborem w kwiecie walki; `until` wybrałby w tym czasie Atak),
   Spotkania wypisują się same: `BATTLE z Slime1 na (17, 20)` i `BATTLE koniec (Slime1): wygrana` (albo `przegrana`, `ucieczka`) (komunikaty samego testu zostają po polsku).
   Walkę zaczyna ruch w stronę potwora (np. `left:1` obok slime'a; ruch „utknie”, bo zamiast kroku jest spotkanie). Zrzut ekranu walki: `wait:90 shot:walka` po spotkaniu.
   Zachowania losowe (np. potwór sam wchodzi na bohatera) sprawdzaj bez `still`, z długim `wait`, i pamiętaj, że wynik może się różnić między uruchomieniami.
   Przykład: `shot:start up:6 left:10 cell:14,17 shot:po_marszu`
2. Uruchom **z oknem** (bez `--headless`, bo zrzuty wymagają renderowania; okno samo się zamknie). Zrzuty zapisuj w scratchpadzie, nie w repo:
   ```bash
   timeout 90 godot --path . --script res://tools/play_test.gd -- "<scratchpad>/play" "<scenariusz>" > "<scratchpad>/play/log.txt" 2>&1; echo "exit=$?"; grep -E 'START|SHOT|kroki|cell|END|FAIL|ERROR' "<scratchpad>/play/log.txt"
   ```
   Wynik zapisuj do pliku, nie przez potok (`| grep`), bo potok buforuje wyjście i ukrywa kod wyjścia. Test ma własny bezpiecznik 60 s.
   Opcjonalnie 3. argument: ścieżka sceny (`res://scenes/...tscn`), domyślnie scena główna.
3. Przeczytaj wynik: linie z ruchem (`up:6: (21, 23) -> (21, 17), kroki 6/6`), `OK`/`FAIL` i kod wyjścia.
4. **Obejrzyj zrzuty** tylko wtedy, gdy wynik tekstowy nie wystarcza (Read na PNG w skali 1×, bez powiększania; każdy obraz to dużo tokenów, więc najwyżej 1–2). Sprawdź: czy bohater stoi tam, gdzie powinien, kolejność rysowania (czy coś go nie zasłania), kamerę, artefakty pikseli.
5. Najlepszy zrzut wyślij projektantowi (SendUserFile) z jednym zdaniem podpisu; nie czytaj go ponownie.

## Zmiana mapy
Przy każdej zmianie mapy użyj też `/kolizje` (mapa kolizji dla projektanta, szczelny brzeg, footprinty), a przy wnętrzach i budynkach `/wnetrza`.

## Shadery
Przy nowym albo zmienianym shaderze użyj też `/shader` (nagranie `film`, pasek klatek dla projektanta).

## Raport
- Scenariusz, wynik (OK/FAIL), co widać na zrzutach – krótko po polsku.
- Jeśli coś jest nie tak: najpierw sprawdź, czy to błąd gry, czy samego testu (np. za mało kroków, bohater wszedł w drzewo zgodnie z mapą).
- Gdy w grze pojawi się nowy rodzaj interakcji (np. klawisz akcji, walka), rozbuduj `tools/play_test.gd` o nową komendę i opisz ją tutaj.
