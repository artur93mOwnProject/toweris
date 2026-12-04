# Dziennik decyzji

## 2026-12-02
- Nowa gra zamiast Godsunder: jasna, weselsza, turowe RPG jak FF (projektant).
- Bohater zaczyna od poziomu 1 z mieczem i tarczą, tylko Atak; rozwój w klasy (projektant).
- Gra polega na wspinaczce z dna na powierzchnię, piętro = misje + boss (projektant).
- Widok: klasyczne 2D z góry, kafelki 16 px z Ninja Adventure (projektant).
- Bohater generowany w PixelLab, 32 px, pod kafelki 16 px (projektant).
- Nazwa gry: **Toweris** (tower + rise), wybrana przez projektanta; „Upwell” odpada, bo zajęte na Steamie.
- Świat jako gigantyczna wieża-Studnia w głąb ziemi [?] (propozycja AI).
- Ruch bohatera po kratkach (1 krok = 1 kafelek 16 px), klasycznie jak w FF (projektant).
- Kolejność budowy: chodzenie → kolizje i kamera → spotkanie z potworem → walka turowa → XP i poziom → strażnik i wyjście wyżej [?] (propozycja AI).
- Potwory widoczne na mapie zamiast losowych spotkań; gracz może je ominąć albo zaatakować (projektant).
- Potwory rosną z piętrami: piętro 1 klasyczne najsłabsze (slime), potem grzybek, na piętrze 2 np. wilk; później „szalejemy” z pomysłami (projektant).
- Ruch potworów: na start krążą losowo po kilku kratkach, później niektóre gonią lub uciekają [?] (propozycja AI).
- Drużyna: na razie bohater idzie sam, ale ekran walki ma od początku miejsce na maksymalnie 4 bohaterów jak w FF, w jednej prostej kolumnie po prawej (projektant).
- Pierwsza walka: tury po kolei (drużyna, potem potwory), jedna komenda Atak; wygrana usuwa potwora z mapy, przegrana wraca na start piętra z pełnym HP [?] (propozycja AI).
- Statystyki startowe: bohater 30 HP, atak 4–6; slime 12 HP, atak 1–3 [?] (propozycja AI).
- Wygląd okienek walki jest tymczasowy (prosty styl pierwszych FF); później własna ramka, pikselowa czcionka, kursor, tło piętra (projektant).
- PD i poziomy: łącznie 10 PD na poziom 2, 30 na 3, 60 na 4, 100 na 5 (5·(p−1)·p); slime daje 4 PD; bohater +6 max HP i +1 atak na poziom; awans leczy do pełna; PD dostają tylko żywi bohaterowie [?] (propozycja AI).
- Gra po angielsku; teksty przez klucze tłumaczeń (`locale/translations.csv`), polski od razu jako pierwsze tłumaczenie, kolejne języki później (projektant).
- Na razie język wymuszony na angielski (`locale/test="en"` w project.godot), wybór języka w menu później [?] (propozycja AI).
- Strażnik piętra 1: King Slime, wielki slime w koronie (projektant).
- Wyjście z piętra bez napisów: schody / pnącza / wejście do dużego drzewa, przejście prowadzi od razu na piętro 2 (projektant).
- King Slime: 36 HP, atak 2–5, 20 PD; stoi na drodze tuż przed wejściem do wielkiego drzewa u góry mapy [?] (propozycja AI).
- Piętro 2 na razie tymczasowe: ten sam układ lasu, cieplejsze światło, bez potworów; bohater pojawia się na dole drogi [?] (propozycja AI).
- Drużyna (HP, poziom, PD) przechodzi między piętrami w autoloadzie `Game` (projektant zatwierdził plan).
- Każde piętro to osobny świat: kilka lokacji z podróżą między nimi, sklepy, dużo misji; kończy się dość trudnym bossem, który otwiera drogę dalej (projektant).
- **Zmiana wizji świata:** zamiast Studni w głąb ziemi jest Wielkie Drzewo wyrastające ze świata kilku kontynentów na morzu; cel gry to dojść na szczyt. Szczegóły w `docs/03-swiat.md` (projektant).
- Świat na dole: mapa świata z przełączaniem map jak w JRPG (projektant).
- Poziomy drzewa: piętra wewnątrz pnia, każde w innym stylu, głównie wielopoziomowe lochy z bossem; co kilka poziomów mniejszy świat wyżej, po którym się lata (projektant).
- Trudność: słabsze potwory na wejściu poziomu jako sprawdzian; za słaby gracz wraca niżej po poziomy, broń, umiejętności (projektant).
- Skala: 5–10 poziomów drzewa, 10–15 h gry; ton od zabawnego do epickiego (projektant).
- Wcześniejsza decyzja „każde piętro to osobny świat” zastąpiona powyższą strukturą (projektant).
- Nazwy: świat **Nemoto**, wspinacz to **Cruxer** (Gildia Cruxerów, licencja Cruxera); nazwa drzewa inspirowana *Takane no hana* (projektant).
- Walki na mapie świata losowe z opcją wyłączenia w menu; w lokacjach widoczne potwory (projektant).
- Drzewo: największy element mapy, centralnie; wejście tylko z licencją z egzaminu gildii (projektant).
- Bohater: młody chłopak; na egzaminie poznaje przyjaciela, nierozłącznego przez całą grę; inni Cruxerzy dołączają do drużyny (projektant).
- Strony dziennika członka rodziny do zbierania co piętro lub co kilka pięter (projektant).
- Start gry: rodzinna wioska, mama wysyła po drewno, samouczek walki z siekierką w lesie ze slime'ami (projektant).
- Drzewo nazywa się **Hanataka**; ojciec bohatera był Cruxerem, bohater zna jego dziennik i marzy, by jako pierwszy zdobyć szczyt (projektant).
- Imię bohatera nadaje gracz; przyjaciel z egzaminu jest tajemniczy, o podobnym temperamencie, ze znanego klanu (projektant).
- Wstęp: narrator / myśli bohatera w lesie opowiadają o Cruxerach i ojcu, jak w baśni (projektant).
- Wygląd bohatera do przeprojektowania na podstawie grafik koncepcyjnych (projektant).
- Cruxerzy to wojownicy, każdy inny (bez kojarzenia z liną i sprzętem wspinaczkowym); mają specjalną zdolność jak Nen czy ki, do wymyślenia (projektant).
- System mocy: **bloom** (rozkwit). Każdy ma go wrodzony od dziecka; etapy wzrostu nasiono → kiełek → pąk → rozkwit i poziomy mistrzostwa; kategorie w duchu Nen do dopracowania; Crux na później (projektant).
- Kategorie bloomu w kole jak Nen odrzucone: za bardzo kojarzą się z HxH (projektant).
- Bloom: kierunek „wrodzony gatunek kwiatu + szczepy” przyjęty; dodatkowo wewnętrzny bloom rozwija się samemu, a przejście na wyższy etap wymaga rzeczy z drzewa zdobywanych coraz wyżej (projektant).
- Rozwój: 1 punkt za poziom; drzewko umiejętności jako kwiat z 5 płatkami (każdy płatek inna specjalizacja: wojownik, czary…); rzeczy zdobywane na poziomach drzewa otwierają wyższy etap bloomu i wyższe umiejętności (projektant).
- Płatki kwiatu umiejętności: Ostrze (wojownik), Tarcza (obrońca), Żywioł (mag), Źródło (uzdrowiciel), Wiatr (szybkość, uniki); pierścienie = etapy bloomu (projektant).
- Gatunek bohatera: wyrasta z wyborów gracza, a przy pełnym rozkwicie ujawnia się rzadki rdzeń związany z ojcem i szczytem (projektant).

## 2026-12-04
- Prolog: mała wioska w lesie, z dala od ludzi; skałki do nauki wspinania; Hanataka widoczna z każdego miejsca świata na dole (projektant).
- Wioska prawie samowystarczalna (drewno, polowania, handel); podstawowe żywioły z magii (projektant).
- W wiosce kilka domów i sklep starca: siekiera, mikstura, drobiazgi (np. kamień do rzucania za 1–2 obrażeń) (projektant).
- Z ważnych postaci w wiosce jest tylko mama: martwi się, ale rozumie marzenie syna (projektant).
- King Slime to boss lasu przy wiosce i atakuje bohatera w prologu (projektant).
- Egzamin otwarty dla każdego po osiągnięciu wymaganego wieku, bardzo popularny; trzy części, pierwsza w stolicy (pomiar siły, walki, połowa odpada); na egzaminie poznajemy przyjaciela i głównego wroga (projektant).
- Droga z wioski do stolicy dość długa, żeby zdobyć doświadczenie, ale nie za długa (projektant).
- Porządek w dokumentach: krótki kanon `docs/00-canon.md` i roadmapa `docs/04-roadmap.md` (projektant).

## Otwarte pytania
- Nazwa wioski (propozycje: Erabi, Erabara, Eklea) i stolicy; części 2 i 3 egzaminu.
- Czym jest rzadki rdzeń bohatera; czy przełom etapu wymaga próby (walki/zadania).
- Tajemnica szczytu Hanataki i co się stało z ojcem? („los świata” zbyt oklepany)
- Imię i klan przyjaciela.
- ~~Jak działa wybór klasy?~~ Rozstrzygnięte: płatki kwiatu umiejętności, rozwijane stopniowo punktami.
- Skąd dołączają kolejni bohaterowie drużyny (do 4)?
