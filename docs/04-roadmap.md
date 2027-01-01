# Toweris: roadmapa

Kolejność budowy, małymi krokami. `[x]` zrobione, `[ ]` do zrobienia. Kolejność kroków to propozycja AI [?].

## Etap 0: fundamenty (zrobione)
- [x] Mapa lasu, chodzenie po kratkach, kolizje, kamera
- [x] Widoczne potwory i walka turowa (miejsce na 4 bohaterów)
- [x] Doświadczenie i poziomy
- [x] King Slime i wyjście do drzewa (do przerobienia na prolog)
- [x] Teksty po angielsku przez klucze tłumaczeń
- [x] Testy jednostkowe (`/testy`) i zasady jakości kodu (CLAUDE.md)
- [x] Porządek w kodzie walki: reguły (`BattleRules`, wynik ciosu `StrikeResult`), scena na mapie (`BattleStage`), ekran (`BattleHud`), kamera scenek (`CameraDirector`, też w zasadzce); `Battle` tylko prowadzi rundy i ciosy
- [x] Start od środka fabuły w wersji deweloperskiej (`-- --boss`, `data/dev_starts/`)

## Etap 1: prolog (dom, las, King Slime)
- [x] Okno dialogu i narratora (rozmowy z NPC, myśli bohatera)
- [x] Mapa „dom bohatera i okolica”: teren (trawa, kręte ścieżki, drzewa dookoła)
- [x] Dom bohatera i stos drewna, które blokują ruch (płotek później)
- [x] Wspólne przejścia między mapami (MapExit): krawędzie map, drzwi, wejście do drzewa; zamknięte przejścia z kwestią bohatera
- [x] Połączenie dom ↔ las; gra zaczyna się przed domem, narracja tylko za pierwszym razem
- [x] Intro jak w anime: plansze z tekstem narratora, powolny najazd kamery, przenikanie, Enter = dalej, Esc = pomiń; po intro mama woła i gra przechodzi przed dom
  (łóżko dojdzie z wnętrzem domu)
- [x] Wnętrze domu: pokój bohatera na piętrze (po intro wstaje przy łóżku), schody na parter: salon z kuchnią, pokój mamy, łazienka; drzwi przed dom
  (później: bohater leżący w łóżku, gdy będzie grafika)
- [x] Rozmowa z NPC klawiszem akcji; mama przy piecu zleca zadanie z drewnem (flaga `quest_firewood`); las otwiera się dopiero po rozmowie
- [x] Grafika mamy (PixelLab, tania wersja statyczna; do poprawy, gdy ustalimy styl grafiki)
- [x] Siekiera wbita w pieniek przed domem: podniesienie (plecak), ekran ekwipunku pod Esc, siekiera +2 do ataku w walce
- [x] Las prologu: miejsca z drewnem do zebrania, licznik drewna, podpowiedzi w pierwszej walce
- [x] Slime'y-strażnicy przy kłodach; King Slime atakuje z zaskoczenia przy wyjściu z lasu z drewnem (trzęsienie ziemi, dialog, walka); drzewo usunięte z lasu
- [x] Walka: menu komend (Attack / Skill), punkty SP, umiejętności w danych (`data/skills/`), pierwsza umiejętność Cleave (na razie nikt jej nie uczy)
- [x] Pancerz King Slime'a: zwykły atak nie działa, bohater w walce uczy się mocnego cięcia (Cleave), które go rozbija; pancerz odrasta po 3 rundach
- [x] Komenda Equip w walce: zmiana broni kosztuje turę
- [x] Karta umiejętności nad listą w walce: zakres obrażeń, SP, cechy
- [x] Przygotowane umiejętności (najwyżej 2 w płatku) + ekran wyboru poza walką (w ekranie ekwipunku pod Esc)
- [x] Żywioły (ogień, woda, ziemia, wiatr, błyskawica), słabości i odporności; strzałki ▲/▼ przy wyborze celu i liście umiejętności, odkrywane trafieniem
- [x] Kwiat umiejętności (Esc → Bloom): tylko znane umiejętności, miejsca w płatku rosną z etapem bloomu (2/4/6/8), Enter wkłada w miejsce umiejętność z listy albo je opróżnia, wszystko w kwiecie jest w walce, R rangi 0–3 za punkty z awansów
- [x] System efektów w walce (wzmocnienia, osłabienia, unieruchomienie; `StatusSet`, `SkillAction`) i działanie 9 nowych umiejętności; podpalenie i ikonki efektów później
- [x] Pierwszy nauczyciel w Erabarze (łowca: nauka umiejętności za złoto), cofanie punktów
- [x] Pierwszy żywioł bohatera: ogień od początku gry (Ember Slash), umiejętności ogólne i żywiołowe; tabela balansu `tools/sim_battle.gd`
- [ ] Bestiariusz na Karcie Cruxera (odkrywa słabości bez próbowania); następne żywioły bohatera ze szczepów
- [ ] Kwiaty łączone z dwóch żywiołów (np. magma), mnożniki umiejętności wzmacniających, leczenie żywiołem, nasycanie broni kwiatem/kamieniem (może po prologu)
- [x] Powrót z drewnem, rozmowa z mamą (drewno trafia do niej, nawiązanie do ojca-Cruxera), plansza „End of Prologue” z logo; gra trwa dalej w domu
- [x] Grafiki intro (projektant generuje wg `art/concepts/intro/PROMPTS.md`, wspólnie wybieramy)

## Domknięcie prologu (projektant, 2026-12-08)
- [x] Znacznik zadania nad postacią: „!” gdy ma zadanie, „?” gdy czeka na zwrot (pole `marker` w regule rozmowy)
- [x] Podpowiedź przy przedmiocie do wzięcia: błysk nad przedmiotem (`marker = Pickup`) i złoty obrys tego, na co bohater patrzy, wspólny dla wszystkich interakcji
- [x] Mapa lokacji pod M: pomniejszony obraz świata z bohaterem, przejściami, celem i legendą (bez mini-mapy w rogu; wyjątek: mapa świata)
- [x] Przegląd prologu: przejście od intro do King Slime'a, poprawki błędów i wydajności, `/code-review`
- [x] Menu z zakładkami pod Esc: Bohater, Kwiat, Plecak, Mapa, System (szkielet; zakładki dopracujemy osobno)

## Grafika prologu (kolejność i koszty: `art/TODO.md`)
- [x] Decyzje o stylu: rozmiary, paleta, kontur (`art/TODO.md`, zasady w `docs/05-zasady-projektu.md`)
- [x] Nowy wygląd bohatera (grafiki koncepcyjne → PixelLab, animacje chodu i walki)
- [x] Próbka stylu: ekran przed domem (kafelki terenu, drzewa, dom piętrowy, światło, cząsteczki); pora dnia później
- [x] Wnętrze domu i mama: pokój bohatera i parter z `create_room` (meble jako obiekty), nowa mama w stylu bohatera; pokój mamy i łazienka później
- [x] Las, slime'y i King Slime: teren i kłody w nowym stylu, turkusowy skaczący slime, King Slime spada z góry w zasadzce, oddycha i lśni w pancerzu
- [x] Efekty ciosów (cięcie, iskra, błysk, liczby, rozpad potwora) i walka na mapie jako arena z dużym kwiatem komend (Atak, Umiejętności, Obrona, Przedmioty, Ucieczka)
- [ ] Interfejs: ramki okien, ~~czcionka pixelowa~~ (zrobione 2026-12-09: m6x11plus), ikony
- [x] Statystyki w walce: Obrona, Obrona magiczna, Moc, Szybkość, Szczęście (z testami)
- [x] Menu, zakładka Bohater: karta postaci z pełnymi statystykami, przełączanie postaci
- [x] Menu, zakładka Ekwipunek (jak Diablo): oddychająca postać, sylwetka (PixelLab) z 6 ramkami na częściach ciała, wybór z plecaka z podglądem statystyk
- [x] Warstwy rzeczy na postaci w zakładce Ekwipunek (tylko w menu): siekiera w dłoni; kolejne rzeczy dostaną warstwę, gdy powstaną

## Później w etapie 1 (po prologu)
- [x] Mapa wioski Erabara (`build_village.gd`): rynek ze studnią, sklep i chata mieszkańców z wnętrzami (`build_village_rooms.gd`), 3 domy, strumień z mostkiem, płot, beczki, wóz, latarnie, drogowskaz; połączenie z domem (po prologu); wyjście na staw zamknięte (placeholder)
- [x] Wioska na poziomie domu, lasu i stawu: gęsty las, góry, wijący się strumień, stawek z zatoką, smugi słońca (ostatni plener ze starym lasem)
- [x] Mapy skałek i stawu (klif, skały do wspinaczki, pomost)
- [x] Mieszkańcy wioski z dialogami (sklepikarz z portretem, mieszkanka, mieszkaniec, dziecko, łowca) i drogowskaz; portrety w oknie dialogu (`DialogueLine.portrait`); portrety bohatera i mamy do podpięcia w ich dialogach
- [x] Złoto i sklep starca: siekiera, mikstura, kamień do rzucania (ikony mikstury i kamienia: `art/TODO.md`)
- [x] Przedmioty w walce (komenda Item)

## Etap 2: droga do stolicy
- [x] Mapa świata od nowa: Hanataka w środku, korzenie i krainy, morze, minimapa, przyspieszenie (F) i skrót losowych walk (B)
- [x] Staw i skałki mniej „pudełkowate” (nieregularne brzegi, piętrowe góry, wodospad, żywa woda i światło), jak mapa świata
- [x] Mapa domu bohatera w stylu stawu (góry, oczko z żywą wodą, podwórko, nierówny las)
- [x] Mapa lasu prologu w stylu stawu (gęste kępy, polany w słońcu, góry w rogach)
- [x] Mapa świata (pierwszy region) w miniaturze, z losowymi walkami i opcją ich wyłączenia (`data/encounters/`)
- [ ] Miasteczko po drodze, pierwsze misje (Kohaku)
  - [x] Plener Kohaku, wejście z mapy świata, misja z paczką (starzec → karczmarka)
  - [x] Wnętrze karczmy i płatny odpoczynek
  - [x] Misje z bursztynem i dzikiem, linijki celu w rogu, sztolnia bursztynu z czterema potworami (do oceny projektanta)
  - [x] Sztygar przy bramie do sztolni w Kohaku, chodzący mieszkańcy, wnętrze karczmy, portrety w rozmowach, ciosy potworów (do oceny projektanta)
  - [ ] Własna grafika miasteczka (`art/TODO.md`, punkt 9)
- [x] Nowy wygląd mapy świata: wypukłe korzenie, pasma gór, wmalowane źródło, wioska i Kohaku, nazwy nad wejściami (śniegi i pustkowie później)
- [x] Kohaku: korzeń i wejście do sztolni w stylu nowej mapy świata; w Kohaku także skały
- [x] Skały w Erabarze, lesie, nad stawem, na skałkach i przy domu w stylu Kohaku
- [x] Przejście pod korzeniem jako osobna mapa (wejście z lewej, wyjście po drugiej stronie); sztolnia i przejście malowane jak korzeń na zewnątrz
- [x] Zapis gry: z menu w każdej chwili, autozapis (nowa mapa, koniec zadania, boss), ekran tytułowy z Kontynuuj
- [ ] Nowe potwory w regionie (warianty żywiołów shaderem podmiany kolorów)
- [ ] Pierwsze 1–2 sety ekwipunku (3 części, aura przy komplecie) i kowal z przekuwaniem (`docs/05-zasady-projektu.md`)

- [ ] Walka: ciekawsze umiejętności i wyzwanie (projektant, 2026-12-23)

## Demo (od intro do licencji Cruxera [?]); lista przed wydaniem: `07-demo.md`
- [x] Zakończenie: strażniczka otwiera drogę do stolicy, kadry, plansza „Koniec dema”, napisy końcowe, powrót do menu
- [x] Spotkanie z odmienionym Higanem (teraz na trakcie do Wakaby, `scripts/world/road_meeting.gd`)
- [x] Trakt do Wakaby: herbaciarnia, dawny kandydat, schowek latarnika, walki z boku drogi (`tools/maps/build_road.gd`, 2027-01-01); grafika tymczasowa
- [x] Próba zagadki w sztolni: latarnie, iskry i żywe korzenie
- [x] Ocena zagadki przez projektanta
- [x] Dwa nowe poziomy sztolni (woda i zastawki, światło i lustra), nowa fabuła odyńca, wybory w rozmowach
- [ ] Ocena nowych poziomów i fabuły przez projektanta
- [x] Zadania poboczne w Kohaku
- [x] Nazwa twórcy w napisach: Sunbloom Games (`data/credits/demo.tres`)
- [x] Dźwięk: 10 utworów, 30 efektów, odgłosy miejsc, osobna głośność muzyki i efektów
- [ ] Odsłuch muzyki i efektów przez projektanta, poprawki
- [x] Obsługa pada od menu do walki, podpowiedzi pokazują przyciski pada
- [ ] Sprawdzenie na prawdziwym padzie
- [x] Symulacja trudności całego dema (`tools/sim_battle.gd`), automatyczne przejście od tytułu do napisów
- [x] Nowy ekran tytułowy, opcje, spis sterowania, pełny ekran
- [x] Trzy zadania poboczne w Kohaku: lampa Tomy, pieśń o odyńcu, znikające bułki
- [x] Ikona, konfiguracja eksportu i skrypt budowania; paczka z danymi przechodzi od nowej gry do napisów
- [x] Szkic strony na itch.io, zrzuty i okładka (`docs/itch/`)
- [x] ~~Próba: iskry i korzeń w walce ze Starym Odyńcem~~ (odrzucone przez projektanta); druga faza bossa zostaje
- [x] Rywal dołącza do walki ze Starym Odyńcem (do oceny projektanta)
- [x] Wnętrza wszystkich domów w Erabarze i Kohaku (7 nowych), z rzeczami do obejrzenia i skrzyniami
- [x] Szablony eksportu Godota 4.7.2 i trzy wersje dema; wersja na Maca uruchomiona, Windows i Linux jeszcze nie sprawdzone na prawdziwym komputerze
- [ ] Sprawdzenie wersji na Windows i Linux na prawdziwym komputerze
- [x] Przejście całego dema przez projektanta od nowej gry i poprawki po nim (2026-12-27)
- [x] Obóz kandydatów między Kohaku a stolicą: próba nie do wygrania, śmierć kandydata, czerwony płatek (2026-12-27)
- [x] Słoneczne ruiny na mapie świata: zagadka z lustrami (2026-12-27; szczegóły [?])
- [x] Kwitnące Wzgórze na mapie świata: znaki rodziców na drzewie (2026-12-27; obietnica ojca zatwierdzona, reszta szczegółów [?])
- [ ] [?] Pierwsza mapa skarbu: uczony z Erabary i źródło na mapie świata (opis w `03-swiat.md`)
- [ ] Wersje na Windows, macOS i Linux (z tekstem licencji Godota), strona itch.io

## Etap 3: egzamin gildii
- [x] Stolica Wakaba, Gildia Cruxerów i plac egzaminu (2026-12-31, gałąź `exam`; do przejścia przez projektanta)
- [x] Część 1: dzwon i dwie walki z kandydatami, Asebi dołącza (2026-12-31, gałąź `exam`; szczegóły [?])
- [x] Menu, sklep i nauka umiejętności w jednym stylu (2026-12-31, gałąź `exam`)
- [x] Część 2 i 3, łączenie w grupy
- [x] Przyjaciel dołącza do drużyny, pojawia się główny wróg
- [x] Licencja Cruxera
- [x] Część 2: noc, świt, labirynt (3 mapy), para w kłopocie, zniknięcie Suzu, strażnik (2027-01-01, gałąź `exam`; do przejścia przez projektanta)
- [x] Część 3: Drzwi Hanataki, próba Liścia, Karta Cruxera, koniec rozdziału (2027-01-01, gałąź `exam`; do przejścia przez projektanta)

## Etap 4: Hanataka, poziom 1
- [ ] Bloom: etapy i kwiat umiejętności z 5 płatkami
- [ ] Pierwszy poziom drzewa (loch) z bossem
- [ ] Pierwsza strona dziennika ojca

## Później
- Kolejne poziomy drzewa, świat w koronie, statek i latanie
- Szczepy, Crux, zapylanie krzyżowe
- Ulepszony wygląd walki (ramki, czcionka, tła), animacje
- Menu wyboru języka
- Promocja: klipy z mechaniką, wycinek gry na Itch.io, karta Steam i Next Fest (`docs/05-zasady-projektu.md`)
