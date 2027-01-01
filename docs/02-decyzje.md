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
- Wioska bohatera nazywa się **Erabara** (od jap. *erabareta*, „wybrany”) (projektant).
- Porządek w dokumentach: krótki kanon `docs/00-canon.md` i roadmapa `docs/04-roadmap.md` (projektant).
- Piszemy profesjonalnie: SOLID, DRY, małe pliki, logika oddzielona od widoku, testy jednostkowe; zasady w CLAUDE.md, skill `/testy` (projektant).
- Testy na własnym lekkim runnerze (`tools/run_tests.gd`) zamiast dodatku GUT/gdUnit4: zero zależności, wystarczy na logikę gry [?] (propozycja AI).
- Dialogi: dane w `data/dialogues/*.tres`, okno na dole ekranu z imieniem mówcy w zakładce, narrator bez imienia, tekst pisany jak maszyną; Enter dokańcza tekst albo idzie dalej; dialog zatrzymuje świat [?] (propozycja AI).
- Tekst narracji na początku lasu (INTRO_1–5) [?] (propozycja AI, do poprawy przez projektanta).
- Układ Erabary: wioska wzdłuż strumienia z kręta drogą i rynkiem zamiast kwadratowego placu; dom bohatera osobno w lasku (projektant).
- Okolica wioski to kilka osobnych map: dom bohatera (start gry; wyjścia do lasu, wioski, na skałki), wioska (wyjścia nad staw i w świat), skałki, staw (projektant).
- Dom bohatera: chatka ze strzechą z kafelków Ninja Adventure (TilesetHouse), stos drewna przy ścianie; płotek później [?] (propozycja AI).
- Do domu bohatera będzie można wejść (wnętrze w osobnym kroku) (projektant).
- Przejścia między mapami jednym mechanizmem (MapExit): krawędź mapy, drzwi i wejście do drzewa działają tak samo [?] (propozycja AI).
- Zamknięte przejścia w prologu (skałki, wioska, drzwi domu) blokują drogę, a bohater mówi: „Mama prosiła, żebym najpierw przyniósł drewno z lasu” [?] (propozycja AI).
- Gra zaczyna się przed domem bohatera; narracja o Hanatace pokazuje się tylko raz, na początku gry [?] (propozycja AI).
- Najpierw cały prolog (dom, las, walki, King Slime, drewno, rozmowa z mamą), wioska potem (projektant).
- Początek gry: intro jak w anime (napisy, animacja drzewa, legenda o Hanatace i Cruxerach), potem bohater budzi się w łóżku, bo mama woła po drewno (projektant).
- Siekiery nie daje mama: jest na zewnątrz, wbita w pień do rąbania; bohater ją bierze i uczy się zakładać przedmioty (projektant).
- Grafiki intro: malowane ilustracje w stylu anime generowane przez projektanta (projektant); motywy: nasiono w człowieku, kwiat rozkwitający na 5 płatków, drzewo, wspinający się, groby (projektant); scenariusz kadrów [?] (propozycja AI).
- Hanataka jest pionowa jak wieża (nie rozłożysta), z wielkim kwiatem na szczycie; w intro śmiałkowie wchodzą przez ogromne drzwi u podstawy pnia (projektant).
- Intro: 7 kadrów po 6–8 s, teksty narratora po angielsku (klucze INTRO_SLIDE_1–6), ostatni kadr z napisem TOWERIS; Enter = następny kadr, Esc = pomiń całe intro [?] (propozycja AI).
- Szczyt Hanataki jest zawsze ukryty w chmurach, widać tylko poświatę kwiatu; kadr 3 v3 to wzór wyglądu drzewa (projektant).
- Logo: sam napis TOWERIS, jasny, w kolorach jak płatki kwiatu (biel, róż, złoto), bez drzewa i kwiatu w literach (projektant); w grze z przezroczystym tłem i miękkim cieniem [?] (propozycja AI).
- Intro zostaje malowane i płynne (rysowane w rozdzielczości okna); gra (mapy, postacie, walka) zostaje w pixel arcie, ale ma to być ładny, nowoczesny pixel art „na miarę 2026” (projektant).
- Malowane ilustracje także w ważnych scenach fabuły (np. pokonanie King Slime, koniec prologu) [?] (propozycja AI).
- Nowoczesny pixel art jak w Octopath Traveler / Sea of Stars: dynamiczne światło i mapy normalnych, pora dnia, cząsteczki, ruch trawy i wody, poświata, bogatsze animacje, z czasem własne kafelki; najpierw próbka stylu na mapie domu, gdy prolog będzie grywalny (propozycja AI, zatwierdzona 2026-12-04).
- Pokój bohatera: jedno pomieszczenie z kafelków wnętrz Ninja Adventure (brązowe ściany, żółta kamienna podłoga), łóżko, komoda, regał, stół ze stołkiem, roślina, beczka [?] (propozycja AI).
- Dom jest piętrowy i trochę realistyczny: pokój bohatera na piętrze, schodami w dół do salonu z kuchnią; na parterze też pokój mamy i łazienka (projektant).
- Układ parteru: kuchnia przy górnej ścianie salonu, stół na środku, schody na piętro w rogu, po prawej pokój mamy (góra) i łazienka z balią (dół), drzwi wyjściowe na dole [?] (propozycja AI).
- Mama stoi w kuchni przy piecu (projektant).
- Rozmowa z NPC: bohater staje obok, patrzy na postać i naciska Enter; co mówi NPC, zależy od flag fabularnych (dane w `data/talks/`) [?] (propozycja AI).
- Mama przy pierwszej rozmowie: piec prawie wygasł, bez drewna nie ugotuje śniadania, siekiera wbita w pieniek na dworze, uwaga na slime'y; potem tylko przypomina [?] (propozycja AI).
- Wyjście do lasu otwiera się dopiero po rozmowie z mamą; wcześniej bohater mówi: „Najpierw zajrzę do mamy w kuchni” [?] (propozycja AI).
- Pieniek z siekierą stoi przed domem obok stosu drewna; to stara siekiera taty; po podniesieniu podpowiedź, żeby założyć ją w ekwipunku [?] (propozycja AI).
- Ekwipunek: Esc na mapie otwiera ekran ekwipunku (na razie tylko broń) z podglądem ataku; siekiera daje +2 do ataku [?] (propozycja AI).
- Po intro bohater stoi przy łóżku (nie leży, bo nie ma jeszcze takiej grafiki); drzwi domu są otwarte, zamknięte zostają tylko wyjścia na skałki i do wioski [?] (propozycja AI).
- Las prologu: 3 zwalone kłody w różnych miejscach lasu; rąbie się je tylko z założoną siekierą (bez niej bohater mówi, że potrzebuje siekiery), każda daje 1 drewno i znika [?] (propozycja AI).
- Licznik „Firewood 0/3” w rogu ekranu, gdy zadanie trwa; po trzecim drewnie bohater mówi, że wystarczy i czas wracać [?] (propozycja AI).
- Pierwsza walka: przed nią podpowiedź (walka turowa, wybór komendy Enterem), po wygranej podpowiedź o doświadczeniu; pokazuje się tylko raz [?] (propozycja AI).
- Las prologu: najpierw walki, potem drewno; przy każdej kłodzie stoi slime-strażnik, którego trzeba pokonać, żeby rąbać (projektant).
- Po zebraniu całego drewna pojawia się pierwszy mini boss, King Slime, i trzeba go pokonać (projektant).
- Umiejętności kosztują punkty (SP/mana), nie mają odnowienia (projektant).
- Pierwsza umiejętność (mocne cięcie bronią sieczną: siekiera, później miecz) bohater odkrywa w walce z King Slime: zwykły atak odbija się od jego pancerza, bohater mówi, że musi spróbować czegoś mocniejszego, i uczy się ciosu, który rozbija pancerz (projektant).
- Słabe i mocne strony potworów: odporność na zwykłe ataki albo żywioły, słabość (super efektywne), leczenie żywiołem (np. żywiołak ognia leczony ogniem, woda super efektywna); broń można nasycić żywiołem kwiatem albo kamieniem (projektant).
- Strażnicy: 3 z 5 slime'ów w lesie stoją przy kłodach; próba rąbania przy żywym strażniku kończy się kwestią „Przy kłodzie czai się slime!” i walką; pokonany strażnik nie wraca; dwa slime'y dalej krążą [?] (propozycja AI).
- ~~Zasadzka King Slime zaraz po trzecim drewnie~~ odrzucone 2026-12-04: King Slime atakuje z zaskoczenia, gdy bohater z drewnem chce wyjść z lasu (projektant).
- ~~Wejście do Hanataki w prologu zamknięte kwestią bohatera~~ odrzucone 2026-12-04: drzewo nie pasuje do gry, usunięte z lasu razem z mapą forest_2; las to ślepa polana (projektant).
- Zasadzka przy wyjściu: ziemia drży, King Slime wyskakuje obok bohatera, bohater się odwraca, walka; po wygranej kwestia „mama czeka na drewno” i bohater od razu wychodzi z lasu; po przegranej King Slime znika i atakuje przy kolejnej próbie wyjścia [?] (propozycja AI).
- Okno dialogu pojawia się u góry ekranu, gdy na dole zasłoniłoby bohatera (jak w klasycznych RPG) [?] (propozycja AI).
- SP: bohater ma 10 SP i +2 na poziom; SP odnawia awans i porażka, po walce nie wracają (później odpoczynek w domu i mikstury) [?] (propozycja AI).
- Pierwsza umiejętność Cleave (pl. „Potężne cięcie”): 4 SP, podwójne obrażenia, wymaga założonej broni siecznej (siekiera, miecz) [?] (propozycja AI).
- Komenda Skill pojawia się w walce dopiero, gdy bohater zna jakąś umiejętność; nieużywalna umiejętność jest szara, u góry ekranu widać opis albo powód (za mało SP, brak broni siecznej) [?] (propozycja AI).
- Pancerz: dopóki jest cały, zwykłe ciosy zadają 0 („Cios odbija się od pancerza!”), a potwór ma chłodny odcień i dopisek „(pancerz)”; Cleave go rozbija i zadaje obrażenia; pancerz odrasta po 3 rundach [?] (propozycja AI).
- Lekcja cięcia: pierwszy zwykły cios w King Slime'a się odbija, bohater mówi, że potrzebuje pełnego zamachu siekierą taty, i uczy się Cleave; kolejne potwory z pancerzem też mogą czegoś uczyć (dane w statystykach potwora) [?] (propozycja AI).
- King Slime: 50 HP, atak 3–5, 20 PD; z symulacji: bohater na 2. poziomie wygrywa w ok. 6 rund i kończy z 9–17 HP [?] (propozycja AI).
- W walce okno dialogu jest zawsze u góry, nad okienkami walki [?] (propozycja AI).
- Koniec prologu: bohater oddaje mamie 3 drewna i opowiada o King Slime'ie; mama mówi, że jest synem swojego ojca, który wracał do domu tak samo „lepki i uśmiechnięty”; bohater zapowiada, że zostanie Cruxerem i wejdzie na szczyt Hanataki; mama: „Najpierw śniadanie” [?] (propozycja AI).
- Po rozmowie plansza na czarnym tle: logo TOWERIS, „End of Prologue”, Enter = dalej; potem gra trwa w domu, a mama ma nową kwestię (zmyj śluz, śniadanie prawie gotowe) [?] (propozycja AI).
- Ekwipunek można zmieniać w walce: komenda Equip (projektant); zmiana broni zużywa turę bohatera, wyjście bez zmiany wraca do komend [?] (propozycja AI).
- Bohater: ok. 14 lat, energiczny, trochę łobuziak; później w fabule przeskok czasowy o 2–3 lata treningu, po którym jest starszy (druga wersja wyglądu) (projektant).
- Znak rozpoznawczy bohatera: długi, wyblakły szal ojca-Cruxera (projektant).
- Kolory bohatera: kasztanowe, rozczochrane włosy, strój w zieleniach i brązach, szal w ciepłej czerwieni; to podstawa palety gry (projektant).
- Postacie na mapie ok. 32 px wzrostu, kafelki 16 px, ekran 480×270 bez zmian (projektant).
- Wygląd bohatera: wariant A z grafik koncepcyjnych (`art/concepts/hero/hero_A1.jpeg`): zielona tunika z podwiniętymi rękawami, pas z sakiewką, brązowe spodnie i buty, długi postrzępiony czerwony szal (projektant).
- Licencja Cruxera to Liść Hanataki (odznaka przypinana do szala, klucz do drzwi drzewa) oraz Karta Cruxera z informacjami (projektant); Karta jako ekran statusu z pieczęciami za bossów pięter [?] (propozycja AI).
- Szale Cruxerów to tradycja, nie dokument gildii; szal zmarłego Cruxera przywiązuje się do jego broni przy grobie (propozycja AI, zatwierdzona 2026-12-04).
- Znak szczególny: na szalu ojca jest puste miejsce po Liściu; brak licencji ojca to wątek jego tajemnicy (propozycja AI, zatwierdzona 2026-12-04).
- Karta Cruxera zawiera bestiariusz: widziane stwory i bossowie wraz z ich słabościami i odpornościami (projektant).
- Skala postaci: płótno 48 px, postać ok. 39 px wzrostu (bohater „Toweris Hero A”); całą grę (mama, potwory, boss, obiekty) dopasowujemy do tej skali (projektant).
- Styl gry: makieta A (słoneczny poranek, nasycone kolory, w duchu Sea of Stars) z piętrowym domem z kominem z makiety B (`art/concepts/style/`) (projektant).
- Slime turkusowy (odcina się od trawy), skacze w miejscu w losowych chwilach; King Slime w zasadzce spada z góry przed bohatera, oddycha (lekkie rozpłaszczanie w kodzie), a w pancerzu w walce przebiega po nim ukośny połysk (propozycja AI, zatwierdzona 2026-12-04).
- Wnętrza z `create_room` w PixelLab (cały namalowany pokój, meble wycięte jako obiekty sortowane po Y), w surowych kolorach bez przemalowania na paletę (projektant).
- Parter w prologu to jeden pokój (kuchnia z salonem); pokój mamy i łazienka później, za zamkniętymi drzwiami [?] (propozycja AI).

## 2026-12-05
- Mama: ok. 40 lat, kasztanowe włosy w koku, długa suknia w zieleni i brązie, kremowy fartuch; wygenerowana w stylu bohatera; stoi przy palenisku na parterze [?] (propozycja AI).
- Budynki i wnętrza trzymają logikę prawdziwego domu: zamknięte ściany bez dziur, schody jak prawdziwe i w tym samym miejscu na obu piętrach, pokoje i drzwi do siebie pasują, dobre kontury i domknięcia; zasady w skillu `/wnetrza` (projektant).
- ~~Schody w domu: jeden bieg przy prawej ścianie parteru w górę ku tylnej ścianie, nad nim na piętrze otwór z balustradą; wejście na górze od lewej obok tylnej ściany [?] (propozycja AI).~~ odrzucone 2026-12-05
- Schody w poziomie: jeden prosty bieg wzdłuż tylnej ściany, na parterze cały bieg wznoszący się po ścianie, na piętrze otwór nad nim z poręczą i podestem za górnym stopniem; bohater widocznie idzie po stopniach, wejście pokazuje strzałka (propozycja AI, zatwierdzona 2026-12-05).
- Schody i podobne elementy generujemy tak, żeby dało się je użyć w innych budynkach (osobne grafiki z przezroczystym tłem) (projektant).
- ~~Walka w miejscu spotkania z odskokiem o kratkę, kwiat wokół bohatera i małe paski pod postaciami.~~ odrzucone 2026-12-05 (mało czytelne, walka w rogu ekranu)
- Walka na mapie jako arena: mapa przygasa, inne potwory znikają, bohater i potwór wybiegają na środek ekranu po dwóch stronach (1/3 i 2/3 szerokości), atak to doskok do celu; po walce wszyscy wracają na swoje kratki (propozycja AI, zatwierdzona 2026-12-05).
- Menu walki to duży kwiat na dole ekranu z płatkami Atak, Umiejętności, Obrona, Przedmioty, Ucieczka; ~~Umiejętności otwierają drugi kwiat z płatkami Ostrze, Tarcza, Żywioł, Źródło, Wiatr~~ (zmienione 2026-12-06); karta drużyny z HP/SP liczbami w prawym dolnym rogu, nad potworem nazwa, pasek HP i ikona zamiaru, kolejka tur u góry (propozycja AI, zatwierdzona 2026-12-05).
- Obrona: połowa obrażeń do następnej własnej tury i +1 SP; Ucieczka: 50% szans, każda nieudana próba +25%, z zasadzki i od bossa nie da się uciec [?] (propozycja AI).
- Pole walki jest czyste: drzewa, kamienie i kłody nachodzące na arenę znikają na czas walki i wracają po niej; pole rośnie z liczbą walczących (drużyna i potwory w lekkim skosie po swoich stronach), a postacie stają tylko na kratkach, po których da się chodzić (propozycja AI, zatwierdzona 2026-12-05).
- Kwiat walki obraca się: wybrany płatek jest zawsze na górze, ~~pod złotym pierścieniem~~ ze złotym obrysem (projektant; obrys zamiast pierścienia: propozycja AI, zatwierdzona 2026-12-05).
- Wybór celu w walce: po Ataku albo umiejętności strzałki przesuwają cel po stojących potworach od lewej do prawej (w kółko), Enter potwierdza, Esc wraca do kwiatu; wskazany potwór ma żółtą nazwę i kołyszącą się strzałkę; przy jednym stojącym potworze wybór jest pomijany (propozycja AI, zatwierdzona 2026-12-05).
- Nad potworem zwykle tylko ikony zamiaru i pancerza; nazwa i pasek HP wszystkich stojących potworów pojawiają się przy wyborze celu, a pasek trafionego potwora na ok. 1 s po ciosie (propozycja AI, zatwierdzona 2026-12-05).
- Kierunek interfejsu „Zielnik”: okna jak kremowy papier zielnika w ramce z ciemnozielonej łodyżki z listkami i pąkami w rogach, aktywny wybór to rozwinięty pąk; płatki kwiatu walki różne dla każdej komendy (kształt i kolor), wybrany rozwija się ze złotą żyłką (propozycja AI, zatwierdzona 2026-12-05).
- Płatki komend mają własne kształty i kolory z koncepcji „Zielnik” (Atak ostry karmazynowy, Umiejętności szeroki złoty płatek jak u jaskra, Obrona gruby niebieski liść jak u grubosza, Przedmioty zielony liść, Ucieczka pierzasty liliowy) i stoją pionowo, a cały kwiat obraca się wokół zielonego środka (propozycja AI, zatwierdzona 2026-12-05).

## 2026-12-06
- Kwiat tylko w głównym menu walki; Umiejętności i inne podmenu to listy na papierze obok kwiatu, umiejętności pogrupowane po płatkach z kolorowym listkiem płatka przed nazwą; pełny kwiat pięciu płatków zostaje na ekran rozwoju postaci (propozycja AI, zatwierdzona 2026-12-06).
- ~~W walce bohater ma najwyżej 8 przygotowanych umiejętności, wybieranych poza walką~~ zmienione 2026-12-06: 2 na płatek (projektant; pomysł limitu: propozycja AI).
- Każda umiejętność należy do płatka swojej roli; znasz ich dużo (np. ~5 na płatek na etap, łącznie ~25), a do walki wybierasz ~~2 z każdego płatka, razem 10~~ (zmienione niżej: miejsca kwiatu) (projektant, 2026-12-07). Wybór prosto w kwiecie umiejętności, R podnosi rangę; osobna lista w Ekwipunku usunięta (propozycja AI, zatwierdzona 2026-12-07).
- Kwiat umiejętności nie ma z góry wpisanych umiejętności: pokazuje tylko znane, każdą w płatku jej roli; nie podpowiada, skąd wziąć nieznane (projektant, 2026-12-07).
- Miejsca kwiatu to sloty: każdy etap bloomu daje 2 miejsca w płatku (nasiono 2, kiełek 4, pąk 6, rozkwit 8) i pozwala uczyć się umiejętności wyższego etapu. Enter na miejscu otwiera listę znanych umiejętności, które pasują, albo „zostaw puste”; wszystko, co stoi w kwiecie, jest w walce (limit rośnie z bloomem). Miejsce przyjmuje umiejętność swojego etapu albo niższego (np. 4 umiejętności nasiona na pierścieniach nasiona i kiełka), nigdy wyższego (projektant, 2026-12-07). Zastępuje „2 na płatek do walki” i „Enter bierze do walki albo odkłada”. Nowa umiejętność sama trafia w pierwsze wolne pasujące miejsce [?] (propozycja AI).
- Nad listą umiejętności karta: nazwa, listek płatka, koszt SP, obrażenia jako zakres (np. 8–12) i cechy (rozbija pancerz, wymaga ostrza, później żywioł); umiejętności wzmacniające pokażą mnożnik (do ataku, obrony, skuteczności), rozwijany z czasem (projektant; karta: propozycja AI).
- Żywioły: ogień, woda, ziemia, wiatr, błyskawica; postać rozwinięta w dwóch żywiołach może rozwinąć kwiat łączony (np. ziemia + ogień → kwiat magmy/lawy) (projektant). Przykładowe pary: ogień + woda → para/mgła, wiatr + błyskawica → burza, ziemia + woda → bagno [?] (propozycja AI).
- Słabości i odporności potworów: przy wyborze celu strzałka ▲ (słaby) / ▼ (odporny) przy umiejętności; widać je dopiero po pierwszym trafieniu danym żywiołem albo z bestiariusza na Karcie Cruxera (propozycja AI, zatwierdzona 2026-12-06).
- Walki są zwykle z jednym potworem (wybór celu się nie pojawia), więc trójkąt ▲/▼ i nazwa potwora pokazują się już przy przeglądaniu listy umiejętności, dla wskazanej umiejętności; po trafieniu komunikat „X jest na to słaby!”/„…odporny…”; słabość ×1,5, odporność ×0,5; slime słaby na ogień, odporny na wodę [?] (propozycja AI).
- Płatki kwiatu umiejętności to role, nie żywioły: Ostrze (atak i umiejętności z nim związane), Tarcza (obrona), Źródło (leczenie, wzmocnienia, aury), Cierń (klątwy, osłabienia) i Korzeń (przywołania, pułapki, unieruchamianie, kontrola pola; projektant wybrał z propozycji AI 2026-12-06) zamiast Żywiołu i Wiatru; żywioł umiejętności pochodzi z wrodzonego gatunku bloomu (bloom wiatru = umiejętności wiatru), a u bohatera ze szczepów zdobywanych na poziomach drzewa (propozycja AI, zatwierdzona 2026-12-06).
- Rzadki rdzeń bohatera to kwiat słońca (moce światła, dobro); główny wróg ma przeciwny kwiat księżyca albo ciemności (zło). Nie potrzebują siebie nawzajem, ale fabularnie są jakoś powiązani (jak: do ustalenia) (projektant; zatwierdzone 2026-12-06).
- Umiejętności: punkt za poziom wzmacnia znane umiejętności (rangi), nowe uczą nauczyciele za złoto albo surowce, specjalne dają fabuła, osiągnięcia i szczepy (projektant). Drzewko to kwiat czytany od środka (gatunek) na zewnątrz, pierścień na etap bloomu, stan umiejętności widać po kolorze [?] (propozycja AI; układ do wyboru na szkicach).
- Bez dowolnego łączenia żywiołów: magma i podobne to rzadkie szczepy albo gatunki ważnych postaci; na etapie pąka wybór jednej specjalności w płatku [?] (propozycja AI).
- Kwiat walki: zawsze widać wszystkie 5 płatków, niedostępny jest przygaszony zamiast zamieniać się w pąk (projektant, 2026-12-06). Płatki: Atak, Umiejętności, Obrona, Przedmioty (mikstury, kamienie) i Ekwipunek (zmiana broni); ucieczka bez płatka: przytrzymanie Q+E (pad: L+R) ok. 1 s z wypełniającym się kółkiem i napisem w rogu; Esc zostaje dla menu i pauzy (projektant; klawisze: propozycja AI, zatwierdzone 2026-12-06).
- Środek kwiatu walki napełnia się złotem od zadanych i otrzymanych ciosów; pełny pozwala osobnym przyciskiem wywołać cios Crux (projektant).
- Crux: środek kwiatu napełnia się złotem od dołu; obrażenia otrzymane równe całemu HP postaci dają pełny pasek, zadane równe całemu HP celu pół paska; pasek pusty na starcie każdej walki; przycisk C (pad Y), napis „C: Crux” nad podpowiedzią ucieczki; Cios Cruxa: potrójne obrażenia, rozbija pancerz, bez SP [?] (propozycja AI).
- Postacie uczą się tylko umiejętności żywiołu swojego bloomu ~~(bloom ognia: tylko ogniste wersje umiejętności we wszystkich płatkach)~~ (zmienione 2026-12-24: umiejętności ogólnych uczy się każdy); bohater nie ma tego ograniczenia. Na którymś poziomie drzewa okazuje się, że jego bloom to słońce; wcześniej wszyscy biorą go za bloom ognia (projektant, 2026-12-06).
- Rangi umiejętności: nauczona umiejętność ma rangę 0, punkty rozwoju podnoszą ją do 1, 2 i 3, każda kolejna ranga droższa (np. 1, 2, 3 punkty) [?]; nie da się rozwinąć wszystkiego, trzeba wybierać (projektant; koszty: propozycja AI).
- W każdym płatku 2 umiejętności na etap bloomu (40 w kwiecie), zaczynamy od pierścienia nasiona; liczby do poprawiania w trakcie (propozycja AI, zatwierdzona 2026-12-06).
- Cofnięcie punktów u nauczyciela albo w Gildii za złoto, cena rośnie z poziomem (propozycja AI, zatwierdzona 2026-12-06).
- Umiejętności można znać dużo, ale do walki ustawia się ~~najwyżej 2 w każdym płatku~~ tyle, ile miejsc w kwiecie (2/4/6/8 na płatek, zmienione 2026-12-07) (projektant, 2026-12-06).
- Żywioł zmienia typ obrażeń (słabości i odporności), a niektóre umiejętności działają z nim inaczej, bez przekombinowania: np. tarcza z ognia rani atakującego, tarcza z wiatru daje szansę na unik (projektant). Efekt żywiołu jest wpisany w daną umiejętność, nie w każdą (propozycja AI).
- ~~Bohater ustawia żywioł osobno dla każdej umiejętności z tych, które zna (np. atak wodny i obrona ognista naraz); inni mają wszystkie umiejętności w żywiole swojego bloomu (projektant, 2026-12-06).~~ (zmienione 2026-12-24: żywioł jest wpisany w umiejętność).
- Podstawowe żywioły to tylko te 5 (ogień, woda, ziemia, wiatr, błyskawica); lód, lawa i podobne to rzadkie żywioły pochodne (anomalie), które mają tylko niektóre postacie jako wyjątkowe umiejętności (projektant, 2026-12-06).
- Ekran kwiatu umiejętności według szkicu A (kwiat od środka, pierścienie = etapy), wejście z ekwipunku (Esc → Bloom) (projektant, 2026-12-06).
- Pierścień nasiona bohatera: Ostrze: Cleave, Twin Cut; Tarcza: Guard Stance, Counter; Źródło: Mend, Bloom Aura; Cierń: Weaken, Thorn Mark; Korzeń: Snare, Sapling; każda ranga +20% mocy [?] (propozycja AI; działania poza obrażeniami dojdą z systemem efektów).

## 2026-12-08
- Zasady projektu (sety, bestiariusz, grafika 80/20, promocja) zapisane w `05-zasady-projektu.md` (projektant).
- Rozmiary pikseli i paleta bez zmian: zostaje to, co w kanonie i `art/TODO.md` (projektant).
- Długość gry 10–15 h, ale jeśli się rozrośnie, nie skracamy jej sztucznie (projektant).
- Sety: na start 1–2 sety w etapie 2; zapisane zestawy ekwipunku na później (projektant).
- Promocja po etapie 2 (projektant).
- Najpierw domykamy prolog: znaczniki zadań, podpowiedź przy przedmiotach, mała mapa, przegląd całości (projektant; szczegóły [?]).
- ~~Mała mapa stale w rogu ekranu~~ odrzucone 2026-12-08; cała mapa pod klawiszem (projektant; klawisz M: propozycja AI, zatwierdzona 2026-12-08).
- Bez mini-mapy w rogu: wystarczy mapa pod M; o mini-mapie pomyślimy przy mapie świata do przemieszczania się (projektant).
- Po przyjęciu pierwszego zadania raz pojawia się podpowiedź o klawiszu M (propozycja AI, zatwierdzona 2026-12-08).
- Mapa to pomniejszony obraz prawdziwego świata bez drobnych szczegółów, ze znacznikami i legendą; schematyczna siatka kratek odrzucona (projektant).
- Mapa i legenda mają sam zielony obrys; ramka z różami zostaje przy rozmowach, w ekwipunku i kwiecie umiejętności (projektant).
- Cel na mapie wynika ze znaczników rozmów: „!” i „?” ważniejsze niż błysk, a cel na innej mapie zaznacza przejście, które do niego prowadzi; bez znacznika mapa nie pokazuje celu (propozycja AI, zatwierdzona 2026-12-08).
- Znaczniki zadań: „!” i „?” nad postacią lub obiektem, rysowane w kodzie, lekko podskakują; wielokrotnego użytku: wystarczy ustawić `marker` w regule rozmowy w `data/talks/` (propozycja AI, zatwierdzona 2026-12-08).
- Podpowiedzi przy interakcjach: mrugający błysk nad tym, co można wziąć, i złoty obrys postaci lub przedmiotu, na który bohater patrzy; dymek „Enter” odrzucony (projektant wybrał obrys, 2026-12-08). Przy pierwszym obrysie w grze raz pojawia się podpowiedź, że działa klawisz Enter (propozycja AI, zatwierdzona 2026-12-08).
- Przegląd prologu: po zebraniu drewna mapa pokazuje cel „?” prowadzący do domu (dotąd nie pokazywała żadnego) [?] (propozycja AI).
- Zamknięte drogi przy domu mówią neutralnie „Teraz nie mam po co tam iść.” zamiast o drewnie dla mamy, bo to zdanie pada też przed zleceniem i po prologu (propozycja AI, zatwierdzona 2026-12-08).
- ~~King Slime w zasadzce ląduje obok bohatera~~ odrzucone 2026-12-08; bohater odskakuje do tyłu, a King Slime spada przed nim, między nim a wyjściem (projektant).
- Legenda mapy pokazuje też znak „?” w wierszu „Cel” (propozycja AI, zatwierdzona 2026-12-08).
- Menu pod Esc ma zakładki Bohater, Kwiat, Plecak, Mapa, System (bez pustych zakładek; Bestiariusz i Zadania później); Q/E zmieniają zakładkę, M otwiera od razu mapę (projektant).
- Okno menu ma cienką zieloną ramkę zamiast ramki z różami i zajmuje prawie cały ekran; zastępuje to ramkę z różami w ekwipunku i kwiecie poza walką. Q/E zawijają, w otwartej liście Esc cofa, a Q/E i M nie działają; w walce ekwipunek zostaje osobnym małym oknem; w System wybór języka (en/pl, do zamknięcia gry) i wyjście z potwierdzeniem (propozycja AI, zatwierdzona 2026-12-08).
- Czcionka gry: pixelowa m6x11plus (Daniel Linssen; darmowa z podaniem autora w napisach końcowych) w rozmiarze 18, czyli 1 piksel czcionki na 1 piksel gry; odrzucone: Galmuri, Departure Mono, m5x7 (za delikatna do ramki), monogram, Jacquarda Bastarda, Press Start 2P, Monocraft, Ark Pixel (projektant, 2026-12-09). Czcionka nie ma „–”, „…” ani „·”, więc teksty używają „-”, „...” i przecinka; test `tests/ui/test_font.gd` pilnuje znaków w `translations.csv` (propozycja AI).
- Zakładki menu wyglądają jak wstążki z książki zwisające z górnej krawędzi kartki, każda w swoim kolorze; aktywna zjeżdża niżej w pełnym kolorze i przelatuje po niej błysk; na razie zostaje, później może być poprawiana (propozycja AI, zatwierdzona 2026-12-09).
- Statystyki postaci: HP, SP, PD, Atak, Obrona, Obrona magiczna, Moc (siła umiejętności bloomu), Szybkość (kolejność w turze), Szczęście (krytyk i unik); każda musi coś robić w walce, zanim pojawi się w menu (zestaw: propozycja AI + obrona magiczna od projektanta, 2026-12-09).
- Menu: zakładka Bohater to karta postaci z pełnymi statystykami i przełączaniem postaci (działa, gdy w drużynie będzie więcej bohaterów); nowa zakładka Ekwipunek jak w Diablo: postać po lewej, po prawej miejsca na hełm, zbroję, rękawice, buty, broń, tarczę i amulet; założone rzeczy widać na postaci tylko w menu (projektant; zakres: propozycja AI, zatwierdzona 2026-12-09).
- Wzory statystyk w walce: obrażenia × 10/(10 + Obrona); umiejętności z żywiołem zmniejsza Obrona magiczna, resztę zwykła; Moc daje +5% obrażeń umiejętności za punkt; Szybkość ustala kolejność w rundzie (remis: bohaterowie przed potworami); Szczęście = szansa na krytyk w % (×1,5), unik = połowa tego, oba najwyżej 25%; cios Crux zawsze trafia; trafienie zawsze za co najmniej 1. Wartości (Obr/ObrM/Moc/Szyb/Szcz): bohater 2/1/2/5/5, slime 0/0/0/3/2, King Slime 2/1/0/2/3. Wzory: propozycja AI, zatwierdzona 2026-12-09 („wyjdzie w praniu”, można je jeszcze stroić).
- Każda statystyka rośnie z poziomem, ale każdy Cruxer ma własny profil przyrostów (projektant, 2026-12-09). Profil bohatera: Obrona +1, Moc +1, Obrona magiczna, Szybkość i Szczęście +0,5 na poziom (przyrost ułamkowy = +1 co dwa poziomy) (propozycja AI, zatwierdzona 2026-12-09).
- Kolejność: zestaw statystyk w walce → zakładka Bohater → zakładka Ekwipunek bez warstw grafiki → warstwy rzeczy na postaci w menu (propozycja AI, zatwierdzona 2026-12-09).
- Bohater na mapie i w walce nie nosi broni ani zbroi (sam strój); na postaci widać tylko narzędzia do zręcznościowych przejść, np. linę u pasa po jej zdobyciu (do przeskakiwania szczelin, z animacją). Bohatera trzeba będzie wygenerować na nowo bez broni (projektant, 2026-12-09). Widocznych narzędzi jest tylko kilka (lina, może kilof), bo każde to nowy komplet animacji chodu (propozycja AI, zatwierdzona 2026-12-09).
- Zakładka Bohater: karta postaci w dwóch kolumnach (imię, poziom, PD do awansu, HP i SP z paskami, pod kreską po lewej statystyki rosnące z poziomem: Atak, Obrona, Obrona magiczna, Moc, Szybkość, Szczęście; po prawej, co dają w walce: Obrażenia, redukcja obrażeń i magii w %, siła umiejętności, szansa na krytyk i unik) i założona broń tylko do podglądu (podział kolumn: projektant, 2026-12-09); zmiana broni poza walką wraca w zakładce Ekwipunek. Postać przełączają strzałki w lewo i w prawo, przy jednej postaci wyszarzone (propozycja AI, zatwierdzona 2026-12-09).
- Atak i Obrażenia to osobne statystyki: Atak to siła postaci (baza, przyrost z poziomem, premia broni), a Obrażenia ciosu to zakres postaci + Atak (projektant; model: propozycja AI, zatwierdzona 2026-12-09). Liczby bez zmian: bohater Atak 3 + zakres 1-3 (wcześniej 4-6), King Slime Atak 2 + zakres 1-3, slime Atak 0 + 1-3.
- Zakładka Ekwipunek (druga, zaraz po Bohaterze): lewa połowa to postać przodem (powiększona, oddycha) i statystyki z podglądem zmiany przed > po (zielone w górę, czerwone w dół), prawa to sylwetka człowieka (PixelLab) z ramkami położonymi dokładnie na częściach ciała: hełm na głowie, zbroja na klatce, broń na prawej dłoni, tarcza na lewej, jedna ramka na obie stopy (buty; sylwetka ma złączone nogi); ramki dłoni i nóg proporcjonalnie większe od ramek głowy i klatki, a przypinka obok postaci po prawej, na wyblakłym liściu; bez listy miejsc. Rękawic nie ma: 6 miejsc (projektant, 2026-12-10); strzałki skaczą po ramkach, Enter otwiera okienko z pasującymi rzeczami z plecaka i „Zdejmij”, Z/C zmieniają postać (układ: projektant; szczegóły: propozycja AI, zatwierdzona 2026-12-10). Każda postać ma po jednej rzeczy na miejsce, premie się sumują; pozycja rzeczy w ramce to tylko ikona, warstwy na postaci później.
- Zamiast amuletu: miejsce Przypinka na szal (projektant: „dziura w szalu”), pokazane obok postaci jako wyblakły liść z ramką (projektant, 2026-12-10). Do egzaminu jest puste (brak licencji); pierwsza przypinka to Liść Hanataki, później można go podmieniać na kwiaty i odznaki z pięter z premiami. Drzwi drzewa sprawdzają, czy bohater ma Liść, a nie czy go nosi (propozycja AI, zatwierdzona 2026-12-10).

## 2026-12-10
- Bohater zostaje „Toweris Hero A”: nigdy nie miał broni (to, co przy dłoniach wyglądało jak siekiera, to końce szalika), więc nie generujemy go na nowo; w widoku z przodu końce szalika są schowane za plecy (`tools/art/tuck_scarf_tails.py`); oddechu nie ma: szablon PixelLab `breathing-idle` zmieniał postać, a ręczny oddech projektant odrzucił, więc bohater w menu po prostu stoi (projektant).
- Założone rzeczy widać na postaci tylko w zakładce Ekwipunek, jako warstwy z PixelLab `character_equipment` (kierunek south, płótno 48 px, ok. 6 generacji za rzecz) nakładane od spodu: buty, zbroja, przypinka, hełm, tarcza, broń; pierwsza jest siekiera w prawej dłoni, kolejne rzeczy dostaną warstwę, gdy powstaną (podejście i kolejność: propozycja AI, zatwierdzona 2026-12-10; wygląd siekiery: projektant).

## 2026-12-17
- Pierwszy zestaw ekwipunku: Leather Cap (+1 obrona), Leather Jerkin (+2 obrona), Leather Boots (+1 szybkość), Wooden Shield (+1 obrona, +1 obrona magiczna), Hanataka Leaf Pin (+1 szczęście) i siekiera (+2 atak); to zwykły ekwipunek bez aury, sety z aurą później (propozycja AI, zatwierdzona 2026-12-17).
- Przypinka z liściem nie ma warstwy na postaci (za mała, ok. 5×6 px), widać ją tylko jako ikonę w ramce; pozostałe rzeczy mają warstwy (projektant).

## 2026-12-22 (mapa świata, region 1)
- Mapa świata w miniaturze jak w JRPG: mały bohater, wioska i las jako ikony (projektant).
- Losowe walki umiarkowanie: 8 bezpiecznych kroków po wejściu i po walce, potem 6% na krok (projektant); liczby w `data/encounters/region_1.tres`.
- W losowych walkach regionu 1: slime, grzybek, dzik (projektant).
- Skałki i staw powstają z pomostem i głazami z PixelLab; wspinaczka później (projektant).
- [?] Grupy i liczby: slime 1–2 (waga 60), grzybek 1 (25; HP 16, cios 2–4, 6 PD, 4 zł, słaby na ogień, odporny na ziemię), dzik 1 (15; HP 22, cios 3–5, 9 PD, 6 zł, słaby na wiatr).
- [?] Układ (część o mapie świata zastąpiona 2026-12-23): wejście na mapę świata z północy wioski (droga między domem ochrowym a sklepem, z dala od łowcy); na niej Erabara, góry, lasy, jezioro, Hanataka (tylko widok) i droga na południe do miasteczka, zamknięta do etapu 4. Staw: na wschód od wioski, spokojny. Skałki: na zachód od domu, otwarte po prologu, 3 widoczne slime'y.
- [?] Wyłącznik losowych walk w Esc → System zostaje w ustawieniach gracza (od 2026-12-23); potwory z losowej walki znikają po każdym jej wyniku.

## 2026-12-23 (mapa świata z Hanataką w środku)
- Hanataka stoi na samym środku mapy świata, ogromna; pień znika w chmurach, szczytu nigdy nie widać (projektant).
- Od pnia rozchodzą się korzenie i dzielą ląd na krainy; życie toczy się wokół nich: źródła dają wodę, są też surowce (projektant; szczegóły AI, zaakceptowane). Między krainami przechodzi się pod korzeniami, przejścia otwiera fabuła.
- Mapy mają być nieregularne i różnorodne, bez uczucia chodzenia po kwadracie (projektant).
- Świat kończy się morzem, bez murów i bez zawijania krawędzi; później na statku zawraca mgła (zaakceptowane).
- Przyspieszenie klawiszem F: walka ×1/×2/×3, marsz po mapie świata ×1/×2; dialogi i menu zawsze normalnie (zaakceptowane). Klawisz B: losowe walki wł./wył. na mapie świata.
- Minimapa w rogu tylko na mapie świata (wyjątek od „bez mini-mapy w rogu”); nieodwiedzone krainy pod chmurami, także pod M (zaakceptowane).
- [?] Mapa 160×120 kratek; gotowa kraina 1 (Erabara, południowy zachód). Stolica na południowym wschodzie; za korzeniami mokradła (północny zachód), śniegi (północ), pustkowie (północny wschód).
- [?] Przejście do stolicy to tunel pod korzeniem na wschodzie krainy 1 (zamiast drogi na południe), zamknięty do etapu 4.
- Miasteczko z etapu 4 stoi zaraz za tunelem pod korzeniem, po drodze do stolicy (projektant).
- [?] Blisko drzewa kamera unosi się i pokazuje pień z wrotami; do samych wrót z krainy 1 nie da się dojść.
- Staw i skałki przebudowane według szkicu (propozycja AI, zatwierdzona 2026-12-23): staw ma zatoki, wysepkę i piaszczysty brzeg, skałki to kręta dolina między klifami z uskokami. Las to zwykłe duże drzewa w nierównych kępach (`forest_grass.png` tylko na mapie świata, bo to miniatury).
- Klify na stawie i skałkach zastąpione piętrowymi górami (projektant, 2026-12-23): trawiaste półki ze skalną ścianą na 2 kratki, im wyżej, tym jaśniejsza trawa; na półkach drzewa i kwiaty, na ścianach mech i pnącza. Mapa świata zostaje przy szarych klifach w miniaturze.
- Na góry nie da się wejść (brak schodów i rampy); wejście dopiero ze wspinaczką (propozycja AI, zatwierdzona 2026-12-23).
- Wodospad spływa z gór przez oba piętra do stawu (projektant, 2026-12-23); animowane kafelki rysowane kodem, bez PixelLab.
- Żywa woda (projektant, 2026-12-23): na stawie i w wiosce jeden shader (`living_water`): jaśniejsza płycizna, głębia, fale, piana przy brzegu, błyski; nad stawem smugi słońca, mgiełka i tęcza przy wodospadzie. Wszystko kodem.
- [?] Woda w wiosce ma teraz ten sam mocniejszy błękit co staw (była blada).
- Mapa domu bohatera przebudowana według szkicu (propozycja AI, zatwierdzona 2026-12-23): piętrowe góry po bokach i niski grzbiet za domem, oczko z żywą wodą w lewym dolnym rogu, ogródek, ławka i dąb z huśtawką, nierówny las, smugi słońca. Góry i woda sięgają w głąb mapy, bo pierwszy kadr gry nie pokazuje jej brzegów. Bez wodospadu (zostaje wyjątkowy dla stawu) i bez strumyka przecinającego drogi. Dom, wyjścia i ich blokady bez zmian.
- Mapa lasu prologu przebudowana według szkicu (propozycja AI, zatwierdzona 2026-12-23): gęste kępy drzew z podszytem wchodzą między ścieżki, nieregularne polany z głazami, góry w obu górnych rogach zamykają las, smugi słońca. Bez wody (projektant), bo oczko jest już przy domu. Ścieżki, wyjście, kłody, strażnicy, slime'y i King Slime na swoich kratkach; korony nie zasłaniają kłód ani potworów.
- Mapa wioski przebudowana według szkicu (propozycja AI, zatwierdzona 2026-12-23): gęsty las za domami od północy, piętrowe góry w obu górnych rogach, na południu nierówny pas drzew, smugi słońca. Strumień prosty tylko przy młynie i mostku, dalej wije się i rozlewa; stawek z zatoką; brzegi piaszczyste jak na innych plenerach. Bez wodospadu. Budynki, drogi, wyjścia, mostek i mieszkańcy na swoich kratkach.
- Korony drzew nie zasłaniają drzwi, wyjść, rzeczy ani mieszkańców wioski: pilnuje tego generator (`keep_in_view`) i test (część zatwierdzonego szkicu, 2026-12-23).
- [?] Później: jaskinia na skałkach, zwisające korzenie Hanataki jako miejsca do wspinania.

## 2026-12-23 (zapis gry)
- Grę można zapisać w każdej chwili z menu (Esc → System → Zapisz grę), bez punktów zapisu: gracz musi móc szybko wyjść (projektant).
- Autozapis przy przejściu na inną mapę, po zakończeniu zadania i po pokonaniu bossa (projektant); [?] także po strażnikach w lesie.
- [?] W trakcie walki, dialogu i sklepu nie da się zapisać, bo menu się wtedy nie otwiera.
- [?] „Wyjdź z gry” po potwierdzeniu najpierw zapisuje grę; gdy zapis się nie uda, gra się nie zamyka.
- [?] Gra startuje od ekranu tytułowego (kadr z logo z intro): Kontynuuj, Nowa gra, Wyjdź. Kontynuuj bierze nowszy z dwóch zapisów (gracza i automatycznego); nowa gra pyta o potwierdzenie.
- ~~[?] Przegrana walka bez zmian (start mapy, pełne HP)~~ (zmienione niżej: porażka wczytuje zapis); po wczytaniu gry startem mapy jest miejsce zapisu.
- [?] Język, losowe walki i tempo gry są w osobnych ustawieniach i zostają także przy nowej grze.
- Technicznie: `scripts/save/`, pliki JSON w `user://saves` z numerem wersji i kopią poprzedniego zapisu; próby (`--boss`, mapa z edytora, testy) mają osobne katalogi. Nowy stan gry dopisuj w `SaveCodec`.

## 2026-12-23 (miasteczko Kohaku, etap 4)
- Miasteczko za tunelem to **Kohaku** („bursztyn”), zbieracze żywicy i bursztynu pod ścianą korzenia; tunel z mapy świata prowadzi prosto do niego i z powrotem, druga kraina na mapie świata dojdzie później (propozycja AI, zatwierdzona 2026-12-23).
- Tunel otwiera paczka od starca z Erabary dla karczmarki w Kohaku (po prologu); nagroda 15 zł (propozycja AI, zatwierdzona 2026-12-23).
- Karczma: odpoczynek za 5 zł przywraca HP i SP (projektant zlecił krok z karczmą, 2026-12-23); ~~[?] porażka w walce zostaje bez zmian~~ (zmienione niżej), wnętrze tymczasowo z grafiki sklepu.
- [?] Kolejne misje: bursztyn (3 bryłki, 30 zł) i silny dzik u źródła (skórzane buty); bez dziennika zadań, linijka celu w rogu (propozycja AI).
- [?] Przeskok czasu: nie przed tunelem; decyzja przy etapie stolicy (propozycja AI).
- [?] Droga na wschód (do stolicy) zamknięta kwestią bohatera.

## 2026-12-23 (walka do poprawy)
- Samo zatwierdzanie w walce robi się nudne: gra ma dawać wyzwanie, trzeba dopracować umiejętności i dodać coś wyjątkowego (projektant). Do zaprojektowania w osobnym zadaniu.

## 2026-12-23 (zamiary i przełamanie)
- Walka dostaje zamiary wrogów i przełamanie (projektant, 2026-12-23; wariant: propozycja AI).
- [?] Potwór z mocnym ciosem zapowiada go (traci turę, nad nim ikona), w następnej uderza. Obrona albo Guard Stance przy tym ciosie, a Snare przed nim, przełamują (wyjątek: przed zarodnikami grzybka osłona nie przełamuje): wróg traci turę, dostaje ×1,5, pancerz pęka. Liczby w `data/moves/`.
- [?] King Slime: 80 HP, na zmianę szykuje zgniecenie (19–21), uderza i atakuje zwykle. Cel balansu (test `test_balance.gd`): samym klikaniem wygrana ≤30%, z obroną ≥90%.
- [?] Zwykłe potwory wytrzymują co najmniej 3 zwykłe ciosy; mocny cios szykują z szansą 50% (liczby potworów niżej).
- Krok 2 zlecony przez projektanta (2026-12-23); liczby to propozycja AI:
- [?] Przełamanie daje pół paska Crux. SP wraca do pełna po każdej walce, HP nie (zastępuje „po walce nie wracają” z prologu).
- [?] Guard Stance: −60% obrażeń przez 2 tury (lepsza od Obrony). Twin Cut: dodatkowe ×1,3 na przełamanego. Sidła zrywają szykowany cios.
- [?] Cleave zadaje ×1,5 zamiast ×2: przy odnawianym SP podwójne cięcie zabijało potwory przed pierwszą zapowiedzią, a z Crux sam klik pokonywał króla w 40% prób (teraz 22%).
- Mieszane grupy w losowych walkach (projektant, 2026-12-23); [?] udział: slime 45%, grzybek 15%, dzik 12%, slime+grzybek 16%, slime+dzik 8%, dzik+grzybek 4% (`data/encounters/region_1.tres`).

## 2026-12-23 (każdy potwór inny)
- Potwory mają się różnić sposobem walki, nie tylko liczbami (projektant; tabela: propozycja AI, zatwierdzona 2026-12-23).
- [?] Slime: słaby, czasem skacze (18 HP); uczy zapowiedzi.
- [?] Grzybek: trujące zarodniki (2–4 i 4 HP trucizny przez 3 tury); Obrona tylko osłabia truciznę, Sidła zrywają. Trucizna sama nie powala (zostaje 1 HP) i znika po walce.
- [?] Dzik: twarda skóra (Obrona 5, 26 HP), szarża 15–17; przełamany traci Obronę.
- [?] King Slime bez zmian.

## 2026-12-23 (porażka, lekcja cięcia, ikony)
- Kolejność zlecona przez projektanta („zrób po kolei”); szczegóły: propozycja AI.
- [?] Przegrana walka wczytuje ostatni zapis (ręczny albo autozapis), zabiera 20% złota i leczy do pełna. Zastępuje „start mapy z pełnym HP”.
- [?] Lekcja Cleave u King Slime także wtedy, gdy pancerz pęknie od przełamania (inna pierwsza kwestia).
- [?] Ikony zamiarów 9×9 zamiast „!!” i „*”: czerwony wykrzyknik, zielona chmura (trucizna), żółta gwiazda (przełamany).
- ~~Otwarte: żywioły ataków bohatera; na 3. poziomie samo klikanie z królem znów wygrywa~~ (propozycje z 2026-12-24 niżej).

## 2026-12-24 (nocna praca AI: balans i ogień)
- Praca zlecona przez projektanta („zrób jak najwięcej”); wszystkie szczegóły to propozycje AI do sprawdzenia rano. Raport: `docs/07-nocna-praca.md`.
- [?] Cleave kosztuje 5 SP zamiast 4: samo klikanie pokonuje króla na 3. poziomie w 36% prób (było 96%), czytanie zamiarów nadal w 100%.
- [?] Twin Cut to wykończenie przełamanego: moc 1,1 (było 1,4), premia ×1,6 (było ×1,3). Inaczej byłby tańszym spamem niż Cleave.
- [?] Ikona zamiaru stoi nad głową potwora, nie obok; karta bohatera liczy tury trucizny.
- ~~Bohater ma ogień po walce z King Slime, klawisz T zmienia żywioł ciosu~~ (odrzucone tego samego dnia, niżej).
- [?] Słabości rozdzielone: grzybek słaby na ogień, slime odporny na ogień i wodę, a słaby na błyskawicę (zastępuje „slime słaby na ogień”). Dzik ma Obronę magiczną 3, która znika po przełamaniu.

## 2026-12-24 (ogień od początku, umiejętności ogólne i żywiołowe)
- Bohater ma ogień od początku gry, bo z bloomem się rodzi (projektant).
- Umiejętności dzielą się na ogólne (bez żywiołu, może się ich nauczyć każdy) i żywiołowe (tylko dla bloomu z tym żywiołem) (projektant). Zwykły atak i umiejętności ogólne nie mają żywiołu, żeby ogień był wyborem (propozycja AI, zatwierdzona). Klawisz T usunięty.
- Pierwsza umiejętność ognia: **Ember Slash** / Żarowe cięcie, wrodzona; stare zapisy też ją dostają. [?] Nazwa, moc 1,4, koszt 5 SP, bez wymaganej broni.
- Ogień widać w walce: płomień przy nazwie na liście, karcie i w kwiecie, pomarańczowy błysk, iskry i liczba (projektant chciał, żeby było widać; [?] wygląd rysowany w kodzie).
- [?] King Slime nie jest odporny na ogień, choć zwykły slime jest: inaczej w prologu ogień nie przydałby się nigdzie.

## 2026-12-24 (rozdział Kohaku: sztolnia bursztynu)
- Praca zlecona przez projektanta („sam popracuj, więcej niż w nocy”); wszystkie szczegóły to propozycje AI do sprawdzenia w grze (`godot --path . -- --hollow`).
- [?] **Sztolnia bursztynu** (`hollow.tscn`): jaskinia w korzeniu nad Kohaku, ~~wejście drugim tunelem~~ (zmienione tego samego dnia: plac przed sztolnią, zob. niżej), otwiera je zadanie. Pętla czterech komór, widoczne potwory, źródło na końcu. Bohater niesie krąg światła (bloom ognia).
- [?] Misja z bursztynem: Bursztyniarka (dopiero po oddaniu paczki), 3 bryłki z żył w ścianach, 30 zł. Dwóch żył pilnują potwory.
- [?] Misja z dzikiem: ~~Drwal~~ Sztygar (zmienione tego samego dnia, zob. niżej), **Stary Odyniec** przy źródle (120 HP, pancerz), nagroda: skórzane buty. Źródło jest w sztolni, nie w miasteczku. Na 4. poziomie samo klikanie przegrywa, czytanie zapowiedzi wygrywa w ponad 90% prób.
- [?] Cztery potwory, każdy z inną odpowiedzią: nietoperz wysysa HP (Obrona), chrząszcz ma pancerz (Obrona albo Cleave), pniak unieruchamia korzeniami (ogień albo Obrona), wilk wyciem wzmacnia stado (jeden mocny cios przerywa).
- [?] Nowa zasada: cios w słabość przerywa szykowanie i przełamuje. Dotyczy też grzybka: ogień rozprasza zarodniki.
- [?] Bursztyniarka po zadaniu uczy dwóch umiejętności ognia, po 30 zł i 4 SP: **Tarcza z ognia** (3 tury parzy atakujących) i **Tlący żar** (3 tury obrażeń, także pod pancerzem).
- [?] Linijki celów w rogu pokazują kilka zadań naraz i znikają na czas walki.
- **Walka nigdy nie dzieje się na ścianie**: bohater i wrogowie ustawiają się na obszarze gry, a walka może być też w pionie (projektant). [?] Szczegóły: kilka ustawień (`BattleFormation`), wygrywa najbliższe, w którym nikt nie zachodzi na ścianę; pilnuje tego test na wszystkich mapach z potworami (`test_battle_room.gd`).
- [?] Gdy obie strony padną naraz (np. od ognia), to przegrana.
- [?] Bestiariusz odłożony: według kanonu jest częścią Karty Cruxera, a tę bohater dostaje z licencją.

## 2026-12-24 (wejście do sztolni i życie w miasteczku)
- Wejście do sztolni nie może być po prostu w mieście, ktoś ma dać zadanie; w mieście ma być ruch i tłum statystów (projektant).
- Generacje PixelLab wolno wydawać bez pytania o każdą, do 1 stycznia ma zostać 0 (projektant). Plan: `art/TODO.md`, punkt 10.
- ~~(zmienione 2026-12-26: sztolnia znów w miasteczku)~~ [?] Sztolnia ma własną mapę: **plac przed sztolnią** (`mine_yard.tscn`) na północ od Kohaku. Wejście jest zabite deskami, bo stary odyniec przebił ścianę i za nim weszły potwory. Górnicy siedzą bez pracy.
- [?] Kolejność: paczka → karczmarka wysyła do **Sztygara** → Sztygar zdejmuje barykadę i zleca wygnanie odyńca (skórzane buty, 25 zł, „Kohaku za ciebie poręczy”) → Bursztyniarka dokłada 3 bryłki. Sztygar zastąpił Drwala.
- [?] Po pokonaniu odyńca górnicy wracają do pracy i do miasta, a mieszkańcy mówią co innego.
- [?] Tłum chodzi między przystankami, staje na czas rozmowy i odwraca się do bohatera. Kto daje zadania, stoi w miejscu, żeby znacznik na mapie był prawdziwy. Mieszkańcy Erabary też chodzą.
- [?] W tłumie stoi dwoje kandydatów na egzamin (szermierka i zakapturzona): zaczepka pod dalszą fabułę.
- [?] Portrety w rozmowach dobierane po imieniu (`data/portraits.tres`), także dla bohatera i mamy.
- [?] Potwory mają animację ciosu; obrażenia i balans bez zmian.

## Otwarte pytania

- Kiedy jest przeskok czasowy o 2–3 lata treningu (np. po prologu, przed egzaminem gildii) i co bohater wtedy robi?
- Nazwa stolicy; części 2 i 3 egzaminu.
- Czym jest rzadki rdzeń bohatera; czy przełom etapu wymaga próby (walki/zadania).
- Tajemnica szczytu Hanataki i co się stało z ojcem? („los świata” zbyt oklepany)
- Imię i klan przyjaciela.
- ~~Jak działa wybór klasy?~~ Rozstrzygnięte: płatki kwiatu umiejętności, rozwijane stopniowo punktami.
- Skąd dołączają kolejni bohaterowie drużyny (do 4)?
- ~~Żywioł „wiatr” a płatek „Wiatr”~~ rozstrzygnięte 2026-12-06: płatki to role. Piąty płatek: Korzeń (2026-12-06).
- ~~Lód: osobny żywioł czy odmiana wody?~~ rozstrzygnięte 2026-12-06: żywioł pochodny (anomalia).

## 2026-12-17 (drogowskaz)
- Drogowskaz ma same puste strzałki, bez napisów i symboli. Po podejściu i naciśnięciu akcji okno rozmowy pokazuje, co leży w którą stronę (teksty przez klucze `tr()`, np. `SIGN_VILLAGE_*`). [projektant, propozycja zaakceptowana]

## 2026-12-17 (mapa wioski Erabara)
- [?] Wioska otwiera się po prologu (flaga `prologue_done`); przed nim bohater mówi „Teraz nie mam po co tam iść”. Wyjście ze wsi na staw zamknięte do czasu mapy stawu.
- [?] Układ: główna ulica zachód–wschód przez mostek na strumieniu, rynek ze studnią pod sklepem, chata mieszkańców (czerwony dach) i sklep starca mają wnętrza, pozostałe 3 domy tylko z zewnątrz (drzwi zamknięte).
- [?] Portret w oknie dialogu: ramka 64×64 nad zakładką z imieniem (u góry ekranu pod oknem), ustawiana w kwestii (`DialogueLine.portrait`); na razie tylko sklepikarz.
- [?] Wioska urozmaicona (2026-12-17): kręta droga, owalny rynek ze studnią i dwoma straganami, domy rozrzucone na różnych głębokościach z własnymi ścieżkami, młyn nad strumieniem (znak rozpoznawczy wsi), huśtawka na wielkim dębie, tablica ogłoszeń, ogródki, staw w rogu. Nowe grafiki z PixelLab w stylu domów wioski.

- [?] Bieg jest domyślnym poruszaniem się (krok 0,15 s, animacja `run_*`); przytrzymany Shift (`walk_slow`) zwalnia do chodu (0,27 s, `Hero.step_time`); schody zawsze chodem. Sklepikarz stoi za ladą i rozmawia przez blat (`Interactable.reach_cells`).

- [?] Działania umiejętności nasiona (2026-12-22, liczby w `data/skills/`): Mend leczy 34% HP najbardziej rannego; Bloom Aura +30% obrażeń drużyny na 3 tury; Weaken −30% obrażeń wroga na 3 tury; Thorn Mark +30% obrażeń w wroga na 3 tury; Guard Stance połowa obrażeń na 2 tury; Counter oddaje pierwszy cios; Snare wróg traci turę; Sapling przez 3 tury bije losowego wroga za połowę ciosu; Twin Cut to 2 ciosy. Ranga +20% siły.
- [?] Plan do licencji Cruxera i propozycje fabularne: `docs/06-droga-do-licencji.md`.
- [?] Przedmioty i złoto w walce (2026-12-22): mikstura leczenia przywraca 15 HP, używa jej bohater na sobie i zużywa turę, przy pełnym HP nie da się jej użyć; slime daje 3 złota, King Slime 25; kwota widoczna w zakładce Plecak. Mikstury można kupić w sklepie (wcześniej były tylko w starcie `--boss`).
- Ekonomia Erabary (2026-12-22, liczby w `data/traders/`; propozycja AI, zatwierdzona 2026-12-22): sklep starca sprzedaje miksturę (8 zł), kamień do rzucania (2 zł, 1–2 obrażeń, cały pancerz go odbija) i siekierę (20 zł); każdą rzecz, także broń, można kupić i mieć w kilku sztukach, żeby dać ten sam ekwipunek kilku postaciom (projektant). Łowca stoi w głębi wioski, nie przy wyjściu (projektant); miejsce przy drewnianym domu na południu [?]. Pierwszym nauczycielem jest łowca: Postawa obronna 15 zł, Sidła z pnączy 20 zł, Podwójne cięcie 30 zł; cofanie wszystkich rang 10 zł × poziom. Po prologu gracz ma ok. 34 zł i może dorobić po 3 na krążących slime'ach.

- [?] Animacje walki (2026-12-26): każdy potwór ma cios, trafienie i pokonanie (pada, dopiero potem znika), bohater ma cios, trafienie, rzucanie ręką (umiejętności z żywiołem i te bez ciosu), obronę trzymaną do swojej następnej tury, upadek i radość po wygranej. W obronie trafienie nie zmienia pozy. Ruchy są opcjonalne (`Motion`): postać bez animacji po prostu stoi.

- **Broń, czary i umiejętności w walce** (projektant, 2026-12-26): cios zależy od założonej broni i widać ją w ręku, czary rzuca się z daleka, a każda umiejętność ma własną animację. [?] Szczegóły: broń trzyma swoje ciosy w `Item.battle_frames` (bez broni pięści), umiejętność swój wygląd w `Skill.look` (`SkillLook`: ruch, pocisk, efekt). Z daleka lecą Żarowe cięcie, Tlący żar i Osłabienie; ciernie i pnącza wyrastają pod wrogiem; Cios Cruxa, Potężne i Podwójne cięcie wymagają doskoku. Rzucony kamień też leci.
- **Broń widać przez całą walkę** (projektant, 2026-12-26): bohater trzyma założoną broń także w postawie, w biegu, przy trafieniu, obronie, czarze i upadku; zmiana broni w walce od razu to pokazuje.
- **Miny bohatera w rozmowach** (projektant wybrał portret z 3 minami, 2026-12-26): spokój, radość, zaskoczenie, determinacja. [?] Mina to pole kwestii (`DialogueLine.mood`), grafiki w `data/portraits.tres` pod kluczem np. `NAME_HERO/joy`; postać bez tej miny pokazuje zwykłą twarz. Dobór min do 18 kwestii do oceny.
- **Nowy wygląd mapy świata** (projektant: świat „dziwnie wygląda”; próbka zatwierdzona i podmieniona 2026-12-26): układ i przejścia bez zmian, a teren jest namalowany jako jeden obraz (`WorldPainting`, `tools/art/paint_world.py`) z żywą wodą; ciekawe miejsca (ruiny, kwitnące drzewo) tylko do oglądania.
- **Mapa świata ma być jedną całością** (projektant, 2026-12-26): nic nie może wyglądać na doklejone, lasy i skały nie nachodzą na siebie, a miejsca, do których da się wejść, mają być dobrze widoczne. [?] Jak: ważne miejsca są wmalowane w teren, między korzeniem, górami i lasem jest wolny pas, wejście ma drogę i nazwę widoczną z bliska (`PlaceSign`), a kratka, która wygląda na łąkę, nie blokuje. Kohaku i plac przed sztolnią mają tę samą korę (`PlacePainting`, projektant zlecił 2026-12-26). Skały na wszystkich mapach plenerowych są malowane tak samo: kamienny brzeg dookoła półki znaczy „tu nie wejdziesz”.
- **Demo kończy się po Starym Odyńcu** (projektant zlecił zakończenie, 2026-12-26). [?] Szczegóły: po nagrodzie od Sztygara cel prowadzi do strażniczki przy wschodniej drodze Kohaku (`capital_road_open`). Wyjście na drogę pokazuje 3 kadry (obrazy z intro), planszę „Koniec dema” i napisy (`scenes/intro/demo_end.tscn`), potem ekran tytułowy. Gra zapisuje się w Kohaku przed drogą (`MapExit.is_ending`), więc można dalej zwiedzać. Szybki podgląd: `-- --ending`.
- **Tunel do Kohaku ma mieć sens** (projektant, 2026-12-26: „wejście jest w drzewie, ale później wygląda, jakbyśmy z drzewa wychodzili”). [?] Rozwiązanie: krótka mapa wewnątrz korzenia (`passage.tscn`): od strony Erabary wchodzi się lewym wylotem, idzie łukiem i wychodzi prawym, już po stronie Kohaku; bez walk. (Zmienione tego samego dnia, zob. niżej.)
- **Spójny styl całej gry** (projektant poprosił o przegląd, 2026-12-26). [?] Odstawała sztolnia: teraz jej ściany, ziemię i brzeg wody maluje `tools/art/paint_caves.py`, kolizje zostały na kafelkach. Zakładka Mapa pokazuje malowany teren.
- **Skały w rogu Kohaku poprawione** (projektant, 2026-12-26). [?] Za kamiennym domem jest jedna równa skarpa z drzewami na górze zamiast kilku urwanych półek; samotna skała w prawym dolnym rogu zniknęła, rośnie tam las.
- **Kohaku stoi przed korzeniem, a do korzenia wchodzi się z miasteczka** (pomysł projektanta, układ zatwierdzony 2026-12-26). Z mapy świata wchodzi się prosto do Kohaku, brama w korzeniu prowadzi do sztolni ze Starym Odyńcem. Miasteczko powstało wokół wejścia do korzenia, bo żyje z bursztynu; gdy dzik zajął sztolnię, wszyscy stoją bez pracy. Zastępuje plac przed sztolnią (`mine_yard`, usunięty) i tunel z mapy świata; Sztygar, górnicy, wózek i suszarnia stoją teraz pod bramą.
- **Przejście pod korzeniem to droga do stolicy** (zatwierdzone razem z układem Kohaku): wchodzi się wschodnią drogą, gdy strażniczka ją otworzy, a prawy wylot na razie kończy demo.
- [?] Do Kohaku dalej wpuszcza dopiero paczka od starca; wcześniej bohater mówi, że najpierw zapyta w sklepie.
- [?] **Dźwięk** (2026-12-26, zlecony w planie pracy AI): muzyka i efekty powstają w kodzie (`tools/audio/`, zapis przez `pack.gd`), bo PixelLab wymaga do tego wyższego planu. Każde miejsce ma swój utwór (`data/audio/soundtrack.tres`), bossowie mają osobny (`BattlerStats.is_boss`), a po walce muzyka mapy gra dalej od miejsca, w którym przerwała. Głośność muzyki i efektów 0–10 w menu System. AI nie słyszy efektów, więc wszystko jest do oceny ze słuchu.
- [?] **Pad** (2026-12-26): A wybiera, B wraca i otwiera menu, LB/RB zmieniają zakładkę (razem: ucieczka), Back pokazuje mapę, X tempo gry i ranga, Y Crux i losowe walki, lewy spust zwalnia do chodu. Podpowiedzi same przechodzą na przyciski pada (`ControlNames`); w tekstach zamiast nazwy klawisza jest znacznik, np. `{accept}`.
- [?] **Trudność dema** (2026-12-26, 400–1000 prób na przypadek, `tools/sim_battle.gd`, bez mikstur i ucieczki): liczby bez zmian. Kto czyta zamiary, wygrywa ze Starym Odyńcem w 89–99% prób na poziomie 3–4; kto tylko klika Atak albo Cleave, przegrywa prawie zawsze, zgodnie z celem. Dwie grupy odstają trudnością: pniak z nietoperzem w sztolni (poziom 3: Atak 4% wygranych, Żarowe cięcie 84%, ogień z Obroną 98%) i dzik z grzybkiem na mapie świata (poziom 3: Atak 83% wygranych i 34 z 42 HP, z umiejętnościami i Obroną 100%). Zostają, bo mają dobrą odpowiedź. Jeśli pniak okaże się za trudny w grze, najpierw zdjąć mu nietoperza: samo mniejsze zdrowie (56 → 42) prawie nie pomaga.
- **Muzyka i efekty na razie zostają wszystkie** (projektant, 2026-12-26), będą jeszcze poprawiane.
- **Zadania i sztolnia mają być ciekawsze** (projektant, 2026-12-26): zadania nie mogą polegać tylko na „idź zabij” i „idź pozbieraj”; sztolnia ma być dłuższa, z większą liczbą poziomów i zagadkami. Sposób do wyboru.
- **Próba zagadki w sztolni** (projektant zlecił, 2026-12-26). [?] Zasady: bohater ma dwie iskry swojego ognia, widać je przy nim. Zapalona latarnia zatrzymuje iskrę, zgaszona ją oddaje. Żywe korzenie zagradzają tunele i cofają się, dopóki pali się latarnia w zasięgu 9 kratek (`RootLight`). Zachód uczy zasady, a na wschodzie trzeba zapalić latarnię w głębi, wrócić po iskrę sprzed korzeni i zanieść ją dalej. Każdy ruch da się cofnąć, a test (`test_hollow_puzzle.gd`) sprawdza wszystkie stany: nie można utknąć. Po pokonaniu Starego Odyńca korzenie odpuszczają na stałe.
- **Zagadka z latarniami zostaje, a sztolnia ma być zdecydowanie większa i mieć więcej poziomów** (projektant, 2026-12-26: „Fajna, rób dalej”).
- [?] **Sztolnia ma trzy poziomy** (2026-12-26): 1) latarnie i korzenie, przy źródle szyb w dół; 2) Zalane galerie (`hollow_2`): trzy zastawki przelewają wodę między miejscami, zalana latarnia gaśnie i oddaje iskrę; 3) Serce korzenia (`hollow_3`): latarnie sygnałowe wysyłają promień, a cztery bursztynowe lustra prowadzą go do korzeni. Każdy ruch da się cofnąć, więc nie można utknąć (`test_hollow_puzzle.gd` sprawdza wszystkie stany). Gdy otwiera się coś poza ekranem, kamera to pokazuje. Iskry liczą się osobno na każdym poziomie.
- [?] **Odpoczynek i skrót:** ogniska na poziomie 2 i 3 dają pełne HP i SP oraz autozapis; po walce z odyńcem działa winda z dna do wejścia.
- [?] **Fabuła sztolni:** odyniec oszalał z bólu, bo Sztygar kazał wbić klin w żywy korzeń i trafił go odłamek (dziennik górnika na poziomie 2). Po walce gracz wybiera: wyciągnąć odłamek albo przepędzić odyńca (`boar_freed` / `boar_driven`). W Kohaku mówi Sztygarowi prawdę (klin znika, górniczka daje miksturę) albo milczy (Sztygar dopłaca 25 złota, korzenie dalej drgają). Zmieniają się rozmowy górników i barda. Na dnie jest znak wycięty przez ojca.
- [?] **Wybór w rozmowach:** `Dialogue.choices`, odpowiedź ustawia flagę i może mieć dalszy ciąg.
- [?] **Stary Odyniec ma 160 HP zamiast 120, ale częściej zapowiada szarżę** (szansa 80% zamiast 50%, 2026-12-26). Projektant z nim przegrał, a pomiar pokazał, że dotychczasowe 97–100% dotyczyło tylko gracza, który nigdy się nie myli. Każda zapowiedź to okazja do Obrony i przełamania. Od pełnego zdrowia, na poziomach 5 / 6 / 7: gracz, który zauważa 60% zapowiedzi, wygrywa w ok. 72 / 85 / 95% prób (z cięciem), sam Atak w 0 / 18 / 98%. Mniejsze HP (140) odrzucone: sam Atak wygrywał wtedy w ok. 95% prób na poziomie 6. `tools/sim_battle.gd` mierzy teraz także roztargnionych graczy.
- [?] **Zapis przed bossem:** gra zapisuje się tuż przed walką z bossem stojącym na mapie, więc po przegranej próbuje się od razu znowu, z pełnym HP i SP (przepada 20% złota jak zawsze).
- **Demo ma być gotowe do wydania, z lepszym menu i zadaniami pobocznymi** (projektant, 2026-12-26). Szczegóły niżej to propozycje AI:
- [?] **Menu:** ekran tytułowy ma Opcje (język, pełny ekran, losowe walki, głośność, spis sterowania) i Napisy, a pod „Kontynuuj” widać miejsce i poziom z zapisu. Te same ustawienia są w menu gry; można wrócić do ekranu tytułowego (gra najpierw zapisuje). F11 = pełny ekran.
- [?] **Lampa Tomy** (górniczka): w Zalanych galeriach zgasła lampa jej zmarłego brata. Bohater zapala ją swoim ogniem i zostawia (`lamp_relit`) albo zanosi na górę (`lamp_taken`). Nagroda: Amulet Tomy (przypinka, szczęście +1, obrona +1).
- [?] **Pieśń o odyńcu** (bard): trzech świadków mówi co innego, gracz wybiera, o czym będzie pieśń (`song_monster` / `song_wounded`), 20 złota. Po uleczeniu odyńca bard dopisuje drugą zwrotkę.
- [?] **Znikające bułki** (piekarka): chłopiec i pies naprowadzają na dziewczynę w kapturze, którą okradziono w drodze na egzamin. Gracz ją kryje (`rolls_cover`) albo namawia do przyznania się (`rolls_honest`); mikstura i 15 złota.
- [?] **Zadania poboczne nie prowadzą po świecie** (`TalkRule.side`): znacznik widać nad osobą i na mapie tego miejsca, ale strzałka do innych map pokazuje tylko główny wątek. Cele w rogu znikają na czas rozmowy.
- [?] **Wydanie:** `sh tools/export_demo.sh` buduje wersje na Windows, macOS i Linux bez plików deweloperskich; materiały na itch.io są w `docs/itch/`.
- **Walka ma być mniej pospolita; zwykłe walki służą do nabijania poziomu, a przy bossach trzeba się bardziej napracować** (projektant, 2026-12-26).
- [?] **Iskry w walce z bossem** (próba na Starym Odyńcu, `data/arenas/root_heart.tres`): bohater ma dwie iskry i w swojej turze może przełożyć jedną (V, pad RT) bez utraty ruchu. Przy bohaterze: +15% obrażeń każda; na bossie: parzą co turę, także przez pancerz; na korzeniu: szarża kończy się przewróceniem, potem korzeń dymi 3 rundy. Zwykłe walki bez zmian.
- [?] **Druga faza:** przy połowie HP odyniec wpada w szał, strząsa iskry, a Obrona już go nie przełamuje. Jeden cios nie może pominąć tej fazy. Odyniec ma teraz 200 HP (zamiast 160). Pomiar (600 prób, poziomy 5 / 6 / 7): gracz z iskrami, który przegapia połowę zapowiedzi, wygrywa w 63 / 89 / 97%, sam Atak w 0 / 16 / 92%, sama Obrona bez iskier (80% zapowiedzi) w 1 / 25 / 64%.
- [?] Zakończenie dema: rozważane dwa wydania (małe do Starego Odyńca, duże do licencji Cruxera). Amulet Tomy zajmuje miejsce Przypinki, które do egzaminu miało być puste: do zmiany. Oba czekają na decyzję.
- **Uwagi projektanta po zagraniu (2026-12-26):** dzik praktycznie nie zadał żadnego ciosu; wykorzystanie płomieni podoba się średnio. Iskier nie dajemy innym bossom, dopóki nie ustalimy, co z nimi zrobić.
- [?] **Dzik oddaje** (zastępuje liczby wyżej): po przewróceniu wstaje i od razu bije, zamiast tracić turę; zwykły cios 6–8 (było 2–4); w szale uderza też wtedy, gdy szykuje szarżę; 180 HP. Pomiar (400 prób, poziom 6): bezbłędny gracz wygrywa zawsze, ale traci ok. 41% HP; kto przegapia połowę zapowiedzi, wygrywa w 74%; sam Atak w 8%.
- [?] Poziom 4 to teraz za mało na dzika (dobry gracz 22%, bezbłędny 53%), na 5 jest trudno (58% / 95%), na 6 w sam raz (93% / 100%).
- **Mieszkańcy** (projektant, 2026-12-27): za dużo osób chodziło bez sensu; część ma chodzić, a część być dobrze rozstawiona. [?] Zasada: chodzi tylko ten, kto ma po co. W Kohaku: dzieci bawiące się w berka, zbieracz żywicy, kura, a po odyńcu górnik z bursztynem. Reszta stoi tam, gdzie pracuje (piekarz przy straganie, handlarz przy bursztynie, Babcia przy studni). W Erabarze chodzi tylko dziecko.
- **Do każdego domu z drzwiami da się wejść** (projektant, 2026-12-27): drzwi, które nic nie robią, wyglądają jak błąd; w środku rzeczy do obejrzenia albo skrzynie. Pilnuje tego `tests/maps/test_village_rooms.gd`; nowy dom = nowy wpis w `tools/maps/village_rooms.gd`.
- [?] Siedem nowych wnętrz: młyn, chata łowcy, dom rodziny i dom uczonego (Erabara); dom Babci, warsztat jubilera i dom górników (Kohaku). Nagrody (raz): 15 sztuk złota w młynie i po jednej miksturze u łowcy, uczonego i Babci; zawsze z kartką od gospodarza, żeby bohater nie kradł. W domu górników stoi łóżko Tomy (zmienia się po zadaniu z lampą).
- **Uwaga do balansu:** bot, który idzie prosto przez fabułę i nie nabija poziomu, trafił na dzika na poziomie 3 i przegrał 11 razy, zanim wygrał (2026-12-27). [?] Następną wersję dzika stroimy pod poziom 4–5 albo ktoś w Kohaku ostrzega, żeby najpierw potrenować.
- **Płomienie (iskry) znikają z walk** (projektant, 2026-12-27: „nie rozumiem za bardzo tego podpalenia”). Zastępuje wpisy o iskrach, korzeniu i liczbach dzika wyżej. Iskry zostają w zagadkach sztolni.
- **W walce ze Starym Odyńcem pomaga późniejszy główny rywal** (projektant, 2026-12-27): ma ten sam cel co bohater, ale idzie do niego po trupach, bez zasad; na razie pomaga, potem okazuje się zły na swój sposób i rywalizują.
- **Rywal zmienia się z każdym spotkaniem** (projektant, 2026-12-27): widać, że jest coraz gorszy, a zło działa na niego nie tylko psychicznie, ale i fizycznie. **Imię:** nazwa trującej, niebezpiecznej rośliny, może być po japońsku.
- **Rywal nazywa się Higan** (projektant, 2026-12-27), od *higanbana*, trującej czerwonej lilii pajęczej kojarzonej ze śmiercią. [?] Przedstawia się dopiero po walce ze Starym Odyńcem, wcześniej to „Kandydat na egzamin”.
- **Imiona na później** (projektant, 2026-12-27; użyjemy ich w historii): Shikimi (anyż japoński), Asebi (pieris japoński), Torika (od *torikabuto*, tojad).
- **Higan i główny wróg gry to jedna postać** (projektant, 2026-12-27).
- **Przemiana Higana obejmuje też twarz:** kolor i długość włosów, oczy i resztę wyglądu; z każdym spotkaniem coraz gorzej i coraz bardziej diabolicznie (projektant, 2026-12-27). Każde spotkanie = nowy portret i nowa postać na mapie.
- **Kwiat Higana to czerwona lilia pajęcza, a jego wrodzony Crux jest mroczny: księżyc, cień albo coś podobnego** (projektant, 2026-12-27).
- **Crux Higana to Zaćmienie** (projektant, 2026-12-27): cień zakrywa słońce, przeciwieństwo kwiatu słońca bohatera. [?] W walce: na kilka tur gasną wzmocnienia drużyny i słabnie leczenie, a Higan bije mocniej; rośnie razem z nim, od półmroku do pełnej ciemności w finale. W demie go nie ma.
- **Higan pogarsza się powoli** (projektant, 2026-12-27): wygląd ze stolicy jest w sam raz na drugie spotkanie, kolejne zmiany mają być stopniowe.
- **Stary Odyniec na razie zostaje, jak jest** (projektant, 2026-12-27, po pytaniu o trudność).
- [?] Przemiana idzie etapami jego bloomu (nasiono, kiełek, pąk, rozkwit).
- **King Slime i Stary Odyniec to łatwiejsze walki** (projektant, 2026-12-27); wymagający bossowie po demie [?].
- [?] **Rywal to szermierz z Kohaku** („Kandydat na egzamin”, blond kucyk, niebieski szal); imię do ustalenia. Wpada, gdy dzik przy połowie HP wpada w szał, i bije sam, bez rozkazów. Dzik goni tylko bohatera, bo rywal używa go jako przynęty. Po walce każe dobić leżącego, a w Kohaku komentuje wybór gracza (`data/bosses/rival_guest.tres`).
- [?] **Liczby dzika:** 110 HP, cios 3–5; szarżę zatrzymuje Obrona, także w szale; przewrócony wstaje i od razu bije. Pomiar (400 prób, bez mikstur, poziomy 3 / 4 / 5): kto zauważa 80% zapowiedzi, wygrywa w 63 / 86 / 93%; sam Atak w 0 / 15 / 94%.
- **Ostatnia scena dema: stolica** (projektant zatwierdził pomysł, 2026-12-27): w tłumie kandydatów bohater dostrzega odmienionego Higana, a ten mija go bez słowa; na dłoni ma czerwoną żyłkę, której wcześniej nie było. Bohater dotyka pustego miejsca na szalu. [?] Szczegóły: scena jest po kadrach, przed planszą „Koniec dema” (`scenes/intro/capital.tscn`), Higan ma siwe rozpuszczone włosy i jedno czerwone oko; grafika do podmiany w PixelLab.
- **Gra jest podpisana nazwą Sunbloom Games** (projektant, 2026-12-27), w napisach końcowych i na itch.io. Szybkie szukanie w sieci nie znalazło takiego studia; przed płatną wersją sprawdzić znaki towarowe.
- **Uwagi po przejściu całego dema** (projektant, 2026-12-27): równe odstępy zakładek; opisy nie wychodzą z ramek (długie same się przewijają); kwiat walki mieści się na ekranie; potwory w jaskiniach nie trzymają się ścian; główne postacie mają być wyjątkowe, a nie bohaterem w innych kolorach; ludzie w miasteczku rozstawieni luźniej; brakuje czegoś między Kohaku a stolicą i miejsc do odwiedzenia na mapie świata.
- **Ostatni pierścień kwiatu (Rozkwit) ma jedno miejsce pośrodku płatka, na umiejętność specjalną** (projektant, 2026-12-27). Płatek ma więc 7 miejsc zamiast 8. [?] Wchodzi tam tylko umiejętność etapu Rozkwit; propozycje umiejętności w `docs/03-swiat.md`.
- **Droga z domu do Kohaku musi z siebie wynikać** (projektant, 2026-12-27). [?] Mycie w stawie przed domem, śniadanie (mama mówi o egzaminie w stolicy i wysyła do starca, który szuka kogoś do Kohaku), dopiero potem paczka u starca. Każdy krok ma cel w rogu ekranu.
- [?] Szal to znak bohatera i Higana: nikt inny go nie nosi.
- **Między Kohaku a stolicą jest obóz kandydatów** (projektant wybrał z propozycji, 2026-12-27).
- **Higan zabija i kradnie bloomy, żeruje na nich** (projektant, 2026-12-27). Brodaty kandydat ginie w nocy w obozie i nikt nie wie, kto to zrobił; Higana spotykamy później, już ze zmianami. [?] Każdy skradziony bloom zmienia go trochę bardziej.
- [?] Bloom nie znika po śmierci człowieka, dlatego pusty ślad po piwonii znaczy, że ktoś ją zabrał.
- **Pojedynku w obozie nie da się wygrać, a przegrana nic nie kosztuje** (projektant, 2026-12-27): nauczka, że jest wielu potężnych Cruxerów. [?] Szczegóły: przy połowie HP dziewczyna zadaje cios nie do zatrzymania; po walce wraca HP, SP i zużyte przedmioty.
- **Ktoś kradł bloomy już dawno przed Higanem** (projektant zatwierdził, 2026-12-27): pokazuje to rzeźba w słonecznych ruinach. Kto to był i co go łączy z Higanem, zostaje otwarte.
- **Ruiny na mapie świata da się zwiedzać** (projektant, 2026-12-27). [?] Szczegóły: zagadka z lustrami, dwie skrzynie i rzeźba o kradzieży kwiatów.
- **Lampa w przejściu pod korzeniem** stoi na swoim miejscu, ale obrócona ramieniem do drogi (projektant, 2026-12-27).
- **Kwitnące drzewo na mapie świata ze śladem ojca** (projektant, 2026-12-27). Obietnica ojca wycięta na pniu („Kiedy wrócę, przyprowadzę tu was oboje”) zostaje (propozycja AI, zatwierdzona 2026-12-27). [?] Pozostałe szczegóły: kwiatek mamy obok znaku taty, ławka do odpoczynku i krótka rozmowa z mamą.

## 2026-12-30 (plan pierwszego poziomu)
- **Przyjaciel z egzaminu to chłopak**, więc drużynę zaczyna dwóch chłopaków (projektant). Nazywa się **Asebi**; szczegóły w `06-plan-poziom-1.md`.
- **Agenci w osobnych sesjach mogą commitować na własnych gałęziach** (projektant). `main` i push nadal należą tylko do projektanta.
- **Plan od stolicy do końca pierwszego poziomu zatwierdzony w całości** (propozycja AI, zatwierdzona): stolica Wakaba, trzy części egzaminu, „Las w pniu”, boss Kabuto, pierwsza strona dziennika, przeskok czasu po pierwszym poziomie, amulet Tomy zwalnia miejsce Przypinki. Zamyka to otwarte pytania o te sprawy.

## 2026-12-31 (gałąź `exam`: egzamin, część 1, walka i menu)
- **Wygląd Wakaby** (projektant, 2026-12-30): nad ulicami girlandy z liści tych, którzy wyruszyli na szczyt, plac egzaminu w kręgu korzeni, dzwon na plastrze pnia w Gildii.
- **Wszystko nad głowami postaci jest w ramkach, każdy znak ma swój symbol** (projektant): w walce spokojny zamiar, groźny cios, przełamanie i osłona, na mapie cel główny, poboczny, oddanie zadania, walka, odpoczynek i nowina.
- **Na ciosy wrogów odpowiada się różnie, nie tylko Obroną** (projektant). Nietoperz i chrząszcz: Obrona już nie wystarcza, zamach przerywa mocny cios. [?] Liczby: nietoperz 18–20, chrząszcz 21–23 obrażeń.
- **Menu, umiejętności i kupowanie mają wyglądać jak w dużej produkcji** (projektant), a całe menu trzyma się stylu ekranu umiejętności (projektant). Każda umiejętność i każdy przedmiot ma ikonę na kolorowym kafelku, każda rzecz ma kartę ze wstążką w swoim kolorze, a nowa umiejętność swoją scenę.
- **Sklep ma zakładki** (projektant). [?] Szczegóły: Wszystko, Broń, Ubiór, Zapasy; pokazują się tylko, gdy towary są co najmniej dwóch rodzajów.
- [?] **Fabuła części 1:** kandydat z młotem to brat brodatego zamordowanego w obozie; nerwowy chłopak nazywa się Suzu; pary dobiera się po głosie dzwonu (najgłębszy z najcieńszym: Torika i Suzu, najgłośniejszy z milczącym: Asebi i bohater); Torika mówi o Suzu „wróci w jednym kawałku”, a wieczorem stoi przy nim Higan.
- [?] **Przegrana próba uczy:** poniżej 7. poziomu daje 25 PD, żeby nikt nie utknął w Wakabie. Próbę można powtarzać od razu.
- [?] Bohater mówi w Gildii o morderstwie w obozie i o czerwonym płatku.
- **Mapy do kupienia** (pomysł projektanta): bardzo drogie mapy odkrywają ukryte miejsca, jaskinie i znajdźki, żeby zdobywane złoto dużo znaczyło.
  - [?] Mapa nie pokazuje kropki, tylko rysunek miejsca albo zagadkę; gracz sam musi je rozpoznać.
  - [?] W ukrytym miejscu zawsze jest coś, czego nie da się kupić: umiejętność, przypinka, ślad ojca albo wymagający boss. Nigdy samo złoto.
  - [?] Mapy nie są potrzebne do głównej fabuły.
  - [?] Pierwszą mapę sprzedaje uczony z Erabary, nie kartograf w Wakabie: ze stolicy nie ma powrotu na mapę świata. Prowadzi do źródła; cena 120 zł. Opis: `03-swiat.md`, „Pierwsza mapa skarbu”.
  - [?] Zarobki w demie (z danych, 2026-12-31): zadania ok. 120 zł, dwaj bossowie 50, ruiny 60, zwykłe walki ok. 40, razem ok. 270. Wszystkie lekcje u nauczycieli kosztują 125.
- **Próba dzwonu jest widowiskiem, nie dialogiem** (projektant): kandydaci podchodzą, uderzają i odchodzą, licznik pokazuje punkty, ktoś zdaje, a ktoś odpada. Dzwon bez liścia.
  - [?] Próg to 100 punktów. Kandydat z toporem 64 i lutnista 97 odpadają; młot 142, Suzu 101, Torika 188, Higan równo 100, Asebi 999. Bohater ma 0, a gdy dzwon odzywa się za jego plecami, licznik szaleje i staje na 110: zaliczone (110: projektant).
  - Przytrzymany Enter przyspiesza scenę.
- **Z kandydatem z młotem walczy się tylko na arenie** (projektant): po próbie dzwonu staje na środku ringu.
- **Na ring wychodzą wszyscy razem** (projektant): kto zdał, czeka w sali, aż uderzy bohater. Potem kandydaci ustawiają się w rzędzie, drzwi się otwierają i rząd wychodzi na plac. W sali nikt z nich nie zostaje.
  - **Higan nie czeka** (projektant): jest pewny siebie i nie interesuje się innymi, więc po swoim uderzeniu od razu wychodzi sam.
  - [?] Kto odpadł, wychodzi na miasto od razu. W sali zostają urzędnik, strażniczka i ciekawski w słomkowym kapeluszu, który nie zdaje.
  - [?] Drzwi na plac są zamknięte do końca próby. Czerwony kaptur też uderza w dzwon (121 punktów).
  - [?] Przerwa z bułkami jest przy ringu, nie w sali. Po niej młot schodzi, a czerwony kaptur wchodzi na ring na oczach gracza.

## 2027-01-01 (gałąź `exam`: egzamin do końca)
- **Egzamin ma być ukończony w całości, a mapa świata wyglądać jak w wersji premium** (projektant, 2026-12-31). To zdejmuje wstrzymanie części 2.
- [?] **Noc i świt:** po liście par śpi się nad salą Gildii, o świcie pary zbierają się na ringu i wchodzą do bramy w korzeniu po kolei.
- [?] **Labirynt:** trzy mapy, których samemu przejść się nie da. Asebi idzie za bohaterem; Enter przy płycie wysyła go na nią albo woła z powrotem. Wyjście w tył jest zawsze otwarte.
- [?] **Para w kłopocie:** Goro przygnieciony korzeniem, Moku przy nim. Pomoc to walka z korzeniem we dwóch (przegrana nic nie kosztuje), potem 40 zł. Po odmowie można jeszcze wrócić.
- [?] **Zniknięcie Suzu:** Torika wraca go szukać i przez to nie zdaje; zostają płatek i bułki. Asebi kłamie, że nie zna kwiatu.
- [?] **Strażnik „Stary Splot"** (345 HP) wymaga trzech różnych odpowiedzi. Po nim wspólna technika „Płonący Cierń". Nowe potwory: Ćma Świetlna i Korzonek. Przegrana ze strażnikiem daje +25 PD.
- [?] **Drzwi Hanataki:** jeden Liść na parę. Wziąć, oddać albo przeciąć na pół; każdy wybór ma dalszy ciąg. Potem Karta Cruxera z albumem potworów i koniec rozdziału.
- [?] **Amulet Tomy** jest pamiątką w plecaku i działa stamtąd.
- [?] Imiona: Goro (dziecko górnika), Moku (mchowy kaptur), Sayo (szarfa, partnerka albo partner Higana).
- **Mapa świata malowana od nowa** (projektant: ma wyglądać jak w wersji premium). Kraina 1 bez zmian w przejściach. [?] Stolica za korzeniem, miejsca w dali (latarnia, wrak, szkielet, wieża na lodzie, menhiry), pola i tabliczki z nazwami. [?] Propozycja: odkrywać krainę stolicy po pierwszej wizycie w Wakabie (nie zrobione).
- **Strażnik labiryntu zostaje wymagający** także dla kogoś, kto omija zwykłe walki (projektant, 2027-01-01). Nie dodajemy walk wymuszonych.
- [?] **Demo to cały rozdział pierwszy:** droga na wschód z obozu prowadzi do Wakaby (w jedną stronę), a „Koniec dema” i napisy są po Kartach Cruxera. Scenka z Higanem w stolicy nie jest już pokazywana.

## 2027-01-01 (gałąź `exam-road`: trakt między obozem a Wakabą)
Projektant: w przejściu po Kohaku, przed Wakabą, czegoś brakuje; dodać aktywności, fabułę i informacje, wszystko grywalne. Szczegóły to propozycje AI:
- [?] **Trakt do Wakaby:** nowa mapa między obozem a stolicą (z obozem w obie strony, do Wakaby w jedną), trzy walki z boku drogi, wszystkie do ominięcia.
- [?] **Spotkanie z Higanem** jest na trakcie, nie w samej stolicy: dogania bohatera, mija go bez słowa i odchodzi (kwestie `CAPITAL_*`). Dzięki temu „Wtedy nie powiedziałeś mi ani słowa” na egzaminie ma do czego się odnosić.
- [?] **Herbaciarnia:** sklepik (mikstura 10, kamień 3) i darmowa ławka do odpoczynku. Herbaciarka pamięta mężczyznę z Liściem i w tym samym szalu: zamówił dwie czarki, wypił jedną, szedł z kimś w kapturze. Drugą czarkę „wypije się w drodze powrotnej”. Czarka do dziś czeka.
- [?] **Dawny kandydat:** w południe zrobiło się ciemno, a gdy się ocknął, jego kwiatu nie było. Nie widział nikogo. Radzi chodzić parami.
- [?] **Ogłoszenie Gildii:** podróżować w towarzystwie, nie spać przy drodze, utratę kwiatu zgłaszać w siedzibie.
- [?] **Schowek latarnika** (nieobowiązkowy): cztery latarnie przy drodze zapalane w kolejności z rymowanki na słupku (zła gasi wszystkie); nagroda 30 zł i skórzana czapka, a herbaciarka potem o tym mówi.
- [?] **Do dogadania:** kim był towarzysz ojca; czy kwiat dawnego kandydata i czarka wracają w dalszych rozdziałach.

## 2027-01-01 (uwagi projektanta po przejściu traktu)
Zasady od projektanta:
- **Postać jest w jednym miejscu.** Kto spotkał bohatera dalej w grze, nie stoi już we wcześniejszym miejscu (Higan znika z Kohaku od obozu).
- **Wejścia i wyjścia na środku:** nikt nie przechodzi połową ciała przez futrynę.
- **Budynek z drzwiami** ma wnętrze albo napis, że jest zamknięty.
- **Skrzynia po zabraniu** stoi otwarta.
- **Tej samej zagadki nie powtarzamy** (lustra zostają w słonecznych ruinach i w sercu korzenia w sztolni, której uczą).
- **Dzwon tylko od przodu.**
Propozycje AI: [?] latarnie w kolejności na trakcie zamiast luster; [?] herbaciarnia zamknięta kartką (herbatę podają na dworze).

### Labirynt: czytelność zagadek (uwagi projektanta po przejściu)
- Przy płytach korzeniowych napis nad bohaterem mówi, co zrobi klawisz akcji („stań tu” / „zawołaj Asebiego”) [?].
- Gdy nasiono leży w soku, a most nie rośnie (brak światła), Asebi mówi, co zrobić; w labiryncie 3 osobno o zalanym kwiecie i szczelinie, a żyłka soku łączy szczelinę z sadzawką [?].
- Most w bok leży na całej szerokości korytarza, żeby nie wchodził na ścianę.

### Haczyki dema (projektant zlecił 2027-01-01, szczegóły AI)
- [?] **Noc w południe:** po wyjęciu siekiery słońce gaśnie na jeden oddech, światło zostaje tylko wokół bohatera (pierwszy ślad Zaćmienia).
- [?] **Komora Higana** przed „Koniec dema”: Suzu i Torika (jako dwie ofiary) oplątani pnączami, ich światło spływa do czerwonej lilii. Widzi to tylko gracz.
- Po „Koniec dema” prośba o komentarz na itch.io; adres strony wpisuje się w `demo_end.tscn` (`feedback_url`).
- Ekranu podsumowania po demie nie robimy (to RPG, nie roguelike).
- Zwiastun i GIF-y: tak.
