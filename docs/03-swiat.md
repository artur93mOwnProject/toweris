# Świat Toweris

Dokument roboczy: wizja świata i struktury gry. Pomysły AI oznaczone `[?]`, dopóki projektant ich nie zatwierdzi.
Ustalenia projektanta z 2026-12-02 (odpowiedzi na pytania o świat).

## Ogólny kształt
Gra to wspinaczka na szczyt **Wielkiego Drzewa**, które wyrasta ze świata na dole.
Im wyżej, tym węższy jest świat (drzewo zwęża się ku górze).

## Nazwy (projektant)
- **Nemoto**: świat na dole (od jap. *ki no nemoto*, „u podnóża drzewa”).
- **Cruxer**: ktoś, kto wspina się na drzewo (od *crux*, najtrudniejsze miejsce na drodze wspinaczkowej). Gildia Cruxerów, licencja Cruxera.
- **Hanataka**: Wielkie Drzewo (inspiracja *Takane no hana*, „kwiat na wysokim szczycie”).
  Wygląd (projektant): pionowe jak wieża, nie rozłożyste; na samym szczycie kwitnie wielki kwiat.

```
            ★ Szczyt drzewa (cel gry)
           ╱╲  poziomy drzewa (lochy)
          ╱  ╲
     ☁ Świat w koronie (mniejszy; chmury zamiast morza, latanie)
        ╱      ╲  poziomy drzewa (lochy)
       ╱        ╲
 ≈≈ Świat na dole: kilka kontynentów na morzu ≈≈
```

## Świat na dole (projektant)
- Kilka kontynentów na morzu, różne ukształtowanie terenu: góry, doliny, wyspy itd.
- Podróż po **mapie świata** z przełączaniem map jak w klasycznych JRPG: na mapie świata
  wchodzi się do miast, jaskiń i innych lokacji, które mają własne, szczegółowe mapy.
- Drzewo to największy, wyróżniający się element mapy, ulokowany centralnie; wchodzi się
  do niego, gdy gracz jest gotowy (i ma licencję). Nie musi być widoczne z każdego miejsca.
- Walki: na mapie świata **losowe**, z możliwością wyłączenia w menu; w lokacjach (las, loch…)
  **widoczne** potwory.
- Statek dopiero później; gracz zaczyna od niczego i zdobywa wszystko w trakcie gry.

## Wielkie Drzewo (projektant)
- Poziomy to **piętra wewnątrz pnia**, każde z własnym, unikalnym stylem, na przykład:
  las w drzewie (poziom 1), lawa, cmentarz, stare ruiny, cmentarzysko statków, tęczowa kraina…
  (kolejne wymyślamy na bieżąco).
- Poziomy to głównie **wielopoziomowe lochy**, nie zwykłe kwadraty: rysujemy je razem jak mapę świata.
- Na poziomach mogą być małe sklepy i miasteczka, ale głównie to lochy.
- Co kilka poziomów drzewo wyprowadza do **mniejszego świata wyżej** (np. w koronie):
  podobnego do świata na dole, ale bez wody. Podróżuje się tam czymś latającym:
  balon, statek pływający po chmurach, smok/stworek (do przemyślenia później).

## Trudność i powroty (projektant)
- Na wejściu na poziom są słabsze potwory, na których gracz sprawdza, jak sobie radzi.
- Za słaby: wraca do świata albo na niższy poziom, żeby zdobyć poziomy, nową broń
  albo umiejętność, która działa na potwory danego poziomu.
- Każdy poziom kończy się trudnym bossem, który otwiera drogę wyżej.

## Skala (projektant)
- Na start 5–10 poziomów drzewa.
- Gra na 10–15 godzin, z możliwością rozwoju albo drugiej części.

## Ton (projektant)
- Zabawnie na początku, później poważniej i bardziej epicko, ale wciąż wesoło i z poczuciem przygody.

## Fabuła (projektant)
- **Gildia Cruxerów** bada Wielkie Drzewo; wejść na drzewo można tylko z **licencją**,
  którą zdobywa się na **egzaminie gildii**.
- **Licencja (projektant, 2026-12-04)** ma dwie części:
  - **Liść Hanataki:** odznaka z prawdziwego liścia drzewa, twarda jak metal, przypinana do szala.
    To klucz: wielkie drzwi u podstawy pnia otwierają się tylko przed nim.
  - **Karta Cruxera:** dokument z informacjami o Cruxerze. Propozycja [?]: w grze to ekran statusu
    (imię, poziom, etap bloomu, najwyżej zdobyte piętro) z **pieczęciami** za pokonanych bossów pięter,
    do zbierania jak odznaki.
    **Bestiariusz (projektant):** na Karcie zapisują się widziane stwory i bossowie, z ich słabościami
    i odpornościami (np. pancerz na zwykłe ataki, żywioły).
- **Szale Cruxerów (propozycja AI, zatwierdzona 2026-12-04):** tradycja, nie dokument gildii. Po egzaminie
  szal zawiązuje młodemu Cruxerowi mistrz albo rodzina. Gdy Cruxer zginie na drzewie, towarzysze
  przywiązują jego szal do broni przy grobie (kadr 5 intro). Bohater nosi szal ojca, choć jeszcze na niego
  nie zasłużył; na egzaminie ktoś może się z tego śmiać.
- **Znak szczególny bohatera (propozycja AI, zatwierdzona 2026-12-04):** na szalu ojca jest miejsce po
  przypiętym Liściu, ale samego Liścia brak. Gdzie jest licencja ojca? To wątek tajemnicy ojca. Bohater
  przypnie tam własny Liść po egzaminie.
- **Bohater:** młody chłopak (energia i ciekawość świata w duchu Gona z HxH).
- **Przyjaciel z egzaminu:** na egzaminie bohater poznaje przyjaciela (dynamika w duchu Killuy),
  są nierozłączni przez całą grę. Postać własna, nie kopia.
- Inni Cruxerzy jako towarzysze w drużynie.
- **Cruxerzy to wojownicy, każdy inny**, a nie wspinacze z liną i sprzętem. Mają specjalną zdolność
  (w duchu Nen z HxH czy ki z Dragon Balla), własny system do wymyślenia.
- **Ojciec bohatera był Cruxerem.** Bohater zna jego dziennik od dawna; zbiera kolejne strony
  pozostawione na drzewie, co piętro albo co kilka pięter.
- **Marzenie bohatera:** zostać Cruxerem i jako pierwszy zdobyć szczyt Hanataki.
- **Główny rywal, Higan (projektant, 2026-12-27):** ma ten sam cel co bohater (szczyt), ale idzie do niego po trupach, bez zasad. Najpierw pomaga w walce ze Starym Odyńcem, później okazuje się zły na swój sposób i rywalizują. [?] To szermierz spotkany w Kohaku.
  - **Przemiana (projektant, 2026-12-27):** z każdym spotkaniem jest coraz gorszy; zło zmienia go psychicznie i fizycznie.
  - Zmienia się też twarz: kolor i długość włosów, oczy, coraz bardziej diabolicznie (projektant, 2026-12-27). To on jest głównym wrogiem gry.
  - [?] Etapy:
    1. **Kohaku i odyniec:** złoty kucyk, niebieskie oczy, zdrowa cera, niebieski szal, czysta zbroja.
    2. **Stolica i egzamin:** włosy bledsze i rozpuszczone, cienie pod oczami, jedno oko z czerwoną obwódką, czerwona żyłka na dłoni.
    3. **Drzewo:** włosy długie, białe z czerwonymi końcami, oczy czerwone, żyłki na szyi i policzku, szal poszarpany i w połowie czerwony, pęknięta zbroja.
    4. **Finał:** włosy jak płatki czerwonej lilii pajęczej, czarne białka i świecące źrenice, kwiat wyrasta z ciała, zęby i palce jak kolce.
- **Imię bohatera** nadaje gracz.
- **Przyjaciel z egzaminu:** ciekawy, tajemniczy, o podobnym temperamencie co bohater; pochodzi
  ze znanego klanu (np. słynnego rodu Cruxerów albo innego znanego klanu).
- **Początek gry:** rodzinna wioska. Mama wysyła bohatera po drewno na opał; z siekierką idzie
  do lasu i walczy z pierwszymi, najsłabszymi potworami (slime'y). To samouczek walki.
  W drodze przez las narrator / myśli bohatera opowiadają jak w baśni: kim są Cruxerzy,
  że ojciec był Cruxerem i że bohater marzy, by zostać jednym z nich.
- **Wygląd bohatera** do przeprojektowania: projektant generuje kilka grafik koncepcyjnych,
  wybieramy wspólnie, potem przerabiamy na pixel art 2D.
- „Los świata zależy od szczytu” wydaje się oklepane; do przemyślenia.

## Prolog: rodzinna wioska (projektant, 2026-12-04)
- **Położenie:** wioska w lesie, z dala od większych skupisk ludzi. Ładna okolica: las, woda,
  wzniesienia i skałki, na których chłopak uczy się wspinać.
- **Hanataka** jest tak wielka, że widać ją z każdego zakątka świata na dole, także z wioski.
- **Życie mieszkańców:** wioska jest prawie samowystarczalna. Drewno pochodzi z lasu, a jedzenie
  z polowań. Wymieniają się z innymi przez handel. Ogień i inne podstawowe żywioły biorą z magii.
- **Wielkość:** mała, kilka domów i jeden sklep „spożywczy”. Sprzedawca to starzec. W sklepie można
  kupić siekierę, miksturę i drobiazgi, na przykład kamień do rzucania (1–2 obrażeń).
- **Mieszkańcy:** mama i kilku zwykłych mieszkańców, w tym starzec ze sklepu. Nikogo więcej ważnego.
- **Mama** martwi się o syna, ale rozumie, że każdy marzy o zostaniu Cruxerem.
- **King Slime** to boss lasu przy wiosce. W prologu atakuje bohatera.
- **Korzenie Hanataki (2026-12-23):** jak pasma górskie dzielą Nemoto na krainy. Spod nich biją źródła, więc osady leżą
  przy korzeniach i rzekach; ludzie zbierają żywicę, korę i bursztyn [?].
- **Układ (projektant, 2026-12-04):** wioska wzdłuż strumienia płynącego od strony Hanataki, kręta droga
  zamiast placu, mały rynek ze studnią i sklepem starca na zakręcie, mostek, domy rozrzucone nierówno.
  Dom bohatera stoi osobno, w lasku. Szkic: `art/concepts/erabara/` (plan_01 to pierwsza wersja z placem, odrzucona).
- **Okolica podzielona na osobne mapy** (projektant), połączone wyjściami:
  ```
            Las (slime'y, King Slime)
                     ▲
  Skałki  ◄  Dom bohatera i okolica  ►  Wioska Erabara  ►  Staw
                                              ▼
                                           w świat
  ```
  1. **Dom bohatera i okolica** (pierwszy ekran gry): wyjścia do lasu, do wioski i na skałki.
  2. **Wioska:** rynek, sklep, domy mieszkańców; wyjścia: do domu bohatera, nad staw, w świat.
  3. **Skałki:** trening wspinaczki. 4. **Staw:** z pomostem.
- **Nazwa wioski: Erabara** (od jap. *erabareta*, „wybrany”: wioska wybrańca) (projektant).

## Przebieg prologu (projektant, 2026-12-04)
1. **Intro jak w anime:** po uruchomieniu gry napisy i animacja z drzewem. Krótka opowieść o świecie:
   pośrodku rośnie Hanataka, śmiałkowie próbują wspiąć się na szczyt, droga jest trudna, nikomu się
   nie udało, wielu straciło życie, a ci, którzy się wspinają, to Cruxerzy.
2. **Pobudka:** cięcie, bohater budzi się w łóżku w swoim pokoju na piętrze, bo mama woła, żeby przyniósł drewno (intro to jego sen).
3. **Rozmowa z mamą** w domu (schodami na parter: salon z kuchnią, pokój mamy, łazienka): zadanie przyniesienia drewna.
4. **Las:** pierwsze walki ze slime'ami (samouczek), zbieranie drewna.
5. **King Slime** atakuje z zaskoczenia przy wyjściu z lasu; walka z bossem lasu.
6. **Powrót do domu z drewnem**, rozmowa z mamą, koniec prologu.
**Siekiera (projektant):** mama nie daje siekiery, tylko mówi, że jest na zewnątrz: wbita w pień do rąbania
drewna. Bohater ją wyciąga i uczy się zakładać przedmioty (samouczek ekwipunku).
**Intro:** kadry, teksty narratora i prompty w `art/concepts/intro/PROMPTS.md` [?].
Wejścia do drzewa w lesie przy domu nie ma, bo Hanataka jest daleko: las to ślepa polana z drewnem;
King Slime atakuje z zaskoczenia, gdy bohater z drewnem chce wyjść z lasu (projektant, 2026-12-04).

## Egzamin gildii (projektant, 2026-12-04)
- Egzamin jest znany i bardzo popularny: każde dziecko chce zostać Cruxerem, tak jak u nas
  superbohaterem. Bohatera pcha ambicja: chce być największym Cruxerem i dojść na szczyt.
- Gildia organizuje **otwarty egzamin**. Każdy może się zgłosić po osiągnięciu wymaganego wieku,
  ale ostatecznie wybieranych jest tylko kilka osób.
- **Trzy części** [?] (szczegóły do ustalenia):
  1. **Stolica:** pomiar siły i walki między kandydatami dobranymi według siły; odpada połowa chętnych.
  2. i 3. W innych lokacjach, między innymi łączenie się w grupy.
- Na egzaminie poznajemy najważniejsze postacie gry: przyjaciela, głównego wroga i innych.
- [?] **Dzień pierwszej części w Wakabie:** Asebi drwi z szala, Suzu trzęsie się w kolejce, zapisy u urzędnika, ośmioro kandydatów uderza
  w dzwon (od 100 punktów się zdaje, dwoje odpada), dzwon milczy pod bohaterem i odzywa się dopiero, gdy ten odchodzi. Potem ring: brat brodatego z młotem, przerwa z Asebim, pojedynek z łucznikiem w czerwonym
  kapturze. Wieczorem lista par na placu, pod liśćmi tych, którzy przeszli przed nami.
- **Droga z wioski do stolicy:** dość długa, żeby bohater zdobył trochę doświadczenia, ale nie za długa.

## System mocy: Bloom (Rozkwit)
**Zatwierdzone (projektant):**
- Każdy człowiek ma w sobie **bloom**; Cruxerzy uczą się nim władać.
- Bloom jest **wrodzony**, każdy ma go od dziecka (rodzaj bloomu nie jest wybierany z niczego).
- **Etapy wzrostu** (nasiono → kiełek → pąk → rozkwit) i kolejne poziomy mistrzostwa we władaniu bloomem.
- **Kategorie bloomu** w duchu kategorii Nen z HxH: do dopracowania (propozycja niżej).
- Wybór rozkwitu bohatera = klasa, przy czym bloom jest wrodzony (jak to pogodzić: propozycja niżej).
- **Crux** (pasek, cios specjalny w najtrudniejszym momencie walki): pomysł na później.

**Sok (Sap):** energia bloomu, w grze jako MP [?].

### Odrzucone: Kwiat Pięciu Płatków
Kategorie w kole z % opanowania, wspólne podstawy władania i test z doniczką: za bardzo kojarzą się z Nen z HxH (projektant).

### Bloom jako roślina, która rośnie razem z wspinaczką (kierunek przyjęty)
- **Wrodzony gatunek kwiatu.** Bloom każdego człowieka to inny gatunek kwiatu, z którym się rodzi
  (charakter i styl walki). Bohater ma tylko nasiono: nikt, nawet on, nie wie, jaki kwiat z niego wyrośnie.
  Gatunek odkrywa się w trakcie gry (może łączy się z kwiatem na szczycie Hanataki i z ojcem).
- **Wzrost z Sokiem Hanataki.** Bloom rośnie, gdy Cruxer wspina się wyżej i chłonie Sok drzewa.
  Etapy nasiono → kiełek → pąk → rozkwit przypadają na kolejne światy / grupy poziomów drzewa.
- **Szczepy (grafty).** Na każdym poziomie drzewa rosną inne rośliny; ich nasiona (z potworów,
  skrzyń, misji) bohater wszczepia w swój bloom jako nowe gałęzie = umiejętności. Liczba gałęzi
  rośnie z etapem; szczepy można przesadzać (zestaw umiejętności pod dany poziom, np. ognioodporny
  szczep na poziom lawy). Odpowiada pomysłowi „zdobądź umiejętność, która działa na danym poziomie”.
- **Rozwój wewnętrznego bloomu (projektant):**
  - **1 punkt rozwoju za każdy poziom postaci.**
  - **Drzewko umiejętności w kształcie kwiatu z 5 płatkami;** każdy płatek to inna specjalizacja
    Ostrze (atak), Tarcza (obrona), Źródło (leczenie, aury), Cierń (klątwy, osłabienia), Korzeń
    (przywołania, pułapki, kontrola pola); zmienione 2026-12-06: żywioł daje gatunek bloomu i szczepy, nie płatek.
    Punkty wydaje się na umiejętności w płatkach.
  - **Przełom:** na poziomach drzewa zdobywa się rzeczy, które pozwalają wejść na wyższy etap
    (nasiono → kiełek → pąk → rozkwit); wyższy etap odblokowuje wyższe umiejętności.
  - Każdy płatek ma 4 pierścienie, po jednym na etap; każdy etap daje 2 nowe miejsca (nasiono 2, kiełek 4,
    pąk 6, rozkwit 7; ostatnie miejsce, pośrodku płatka, jest na jedną umiejętność specjalną) i pozwala uczyć się umiejętności wyższego etapu. W miejsce wkłada się (Enter, lista)
    znaną umiejętność płatka z etapu pierścienia albo niższego (np. 4 umiejętności nasiona na pierścieniach
    nasiona i kiełka), nigdy wyższego; miejsce można zostawić puste. Wszystko w kwiecie idzie do walki. Środek kwiatu to wrodzony gatunek: jedna unikalna technika,
    która rośnie z każdym etapem. Przykładowe rzeczy przełomu: Rosa Hanataki, Słój pnia, Owoc Hanataki.
- **Wrodzony gatunek (środek kwiatu):** każdy rodzi się z bloomem jakiegoś gatunku kwiatu, który daje
  cechę stałą i technikę popisową rosnącą z etapem (np. róża: kolce raniące atakującego) [?].
  Towarzysze mają gatunek z góry.
- **Gatunek bohatera (projektant): połączenie.** Przez większość gry gatunek wyrasta z wyborów gracza
  (w co inwestuje punkty), a przy pełnym rozkwicie okazuje się, że bohater ma **rzadki rdzeń**,
  związany z ojcem i szczytem Hanataki. Czym jest rdzeń: do dogadania.
- **Zapylanie krzyżowe.** Bloomy towarzyszy mogą się łączyć we wspólne techniki (np. bohater + przyjaciel).
  Rośnie wraz z przyjaźnią.
- **Klan przyjaciela** słynie z rzadkiego, groźnego gatunku kwiatu (np. trującego albo nocnego).

## Motywacja: wcześniejsza propozycja AI (częściowo przyjęta)
- W świecie działa **Gildia Wspinaczy** (nazwa robocza): odkrywcy, którzy badają Wielkie Drzewo.
  Nikt w historii nie doszedł na szczyt; najwyżej dotarła garstka legend.
- Bohater marzy o zostaniu Wspinaczem. Pierwsze rozdziały to **egzamin gildii**:
  zdobycie licencji otwiera drogę na drzewo (prolog na dole, poziom 1 jako egzamin praktyczny).
- Osobisty powód (do wyboru): zaginiony rodzic-Wspinacz, który zostawił mapę albo dziennik
  z zapiskami z wyższych poziomów; dziennik prowadzi gracza i stopniowo zdradza tajemnicę szczytu.
- Tajemnica szczytu odkrywana w trakcie: na początku przygoda i ciekawość, później powaga
  (np. drzewo choruje, a od szczytu zależy świat na dole), co pasuje do tonu „zabawnie → epicko”.
- Inni Wspinacze jako rywale i przyjaciele: kandydaci do drużyny (do 4 bohaterów).

## Do ustalenia
- Tajemnica szczytu (co jest na górze Hanataki, czego szukał ojciec).
- Co się stało z ojcem.
- Imię i klan przyjaciela.
- Ile kontynentów na dole i co jest na każdym.
- Pojazdy: statek na dole, latanie w świecie w koronie.
- ~~Rola obecnej mapy lasu i King Slime'a~~: las przy wiosce i jego boss w prologu.
- Nazwa stolicy, części 2 i 3 egzaminu.

## Umiejętności specjalne etapu Rozkwit [?] (propozycje AI, 2026-12-27)
Jedna na płatek, każda zmienia walkę, a nie tylko mocniej bije:
- **Ostrze, „Tysiąc płatków”:** cios we wszystkich wrogów; każdy przełamany dostaje drugi.
- **Tarcza, „Mur Hanataki”:** przez jedną turę cała drużyna nie traci HP.
- **Źródło, „Druga wiosna”:** wskrzesza poległego, a reszcie oddaje trochę HP.
- **Cierń, „Czarny cierń”:** wróg traci HP przy każdym własnym ciosie.
- **Korzeń, „Uścisk korzeni”:** wróg traci następną turę, a szykowany cios przepada (na bossów raz na walkę).

## Droga do stolicy i miejsca na mapie świata
- **Obóz kandydatów** (projektant wybrał, 2026-12-27; szczegóły [?]), po drugiej stronie korzenia, przed stolicą:
  1. Wieczór: ognisko, namioty i czworo zdających egzamin. Brodaty kandydat chwali się piwonią, która kwitnie od dziecka.
  2. Dziewczyna w kapturze (ta z Kohaku) wyzywa bohatera na próbę. **Nie da się jej wygrać** (projektant): przy połowie HP
     przestaje się oszczędzać i kończy walkę jednym ciosem. Przegrana nic nie kosztuje. Nauczka: jest wielu potężnych Cruxerów.
  3. Noc przy ognisku. Rano brodaty kandydat nie żyje, a jego piwonii nie ma (projektant). Nikt niczego nie słyszał.
     Zrobił to Higan, ale nikt w grze o tym nie wie.
  4. Przy namiocie leży czerwony płatek, wygięty jak pazur. Dziewczyna: takie sadzi się na grobach. Nikt nie wymienia Higana.
- [?] **Trakt do Wakaby** (projektant zlecił, 2027-01-01; szczegóły AI), między obozem a stolicą: herbaciarnia ze wspomnieniem o ojcu
  (dwie czarki, wypita jedna, towarzysz w kapturze), dawny kandydat, który stracił kwiat w nagłej ciemności w południe, ogłoszenie
  Gildii, schowek latarnika za zagadką z latarniami w kolejności [?] i spotkanie z odmienionym Higanem przed miastem. Los ojca i towarzysz zostają tajemnicą.
- **Słoneczne ruiny** (projektant wybrał, 2026-12-27; szczegóły [?]), nieobowiązkowe, na mapie świata przed Kohaku: soczewka łapie
  słońce, a cztery bursztynowe lustra otwierają jedną z dwóch wnęk (mikstura albo 60 złota i rzeźba). Rzeźba pokazuje kogoś
  z kwiatem jak pazury, a wokół ludzi bez kwiatów: ktoś już dawno przed Higanem kradł bloomy (projektant zatwierdził). Kto ją widział, poznaje potem czerwony płatek.
- **Kwitnące Wzgórze** (projektant zlecił, 2026-12-27; obietnica ojca zatwierdzona, pozostałe szczegóły [?]), nieobowiązkowe, na mapie świata obok Erabary: spokojne miejsce
  bez walk, z ławką do odpoczynku. Na pniu różowego drzewa jest znak taty (liść i kreska), kwiatek mamy i zdanie: „Kiedy wrócę,
  przyprowadzę tu was oboje”. Rodzice wycięli je dzień przed jego wyjazdem. Mamie można o tym opowiedzieć. Nie mówi, co się
  z ojcem stało, a strony dziennika nadal leżą dopiero na Hanatace.
- [?] **Pierwsza mapa skarbu: źródło pod korzeniem** (pomysł map: projektant, 2026-12-31; szczegóły AI), nieobowiązkowe:
  - **Sprzedawca:** uczony z Erabary, którego dotąd nie ma w domu (są jego rysunki Drzewa i książki o korzeniach). Wraca po
    prologu i sprzedaje jeden rysunek za 120 zł. Sam znalazł wejście, ale nie odważył się wejść.
  - **Mapa:** rysunek w Plecaku, bez znacznika na mapie świata. Uczony rysuje świat od strony Drzewa, więc mapa jest obrócona:
    Hanataka jest na dole. Widać most, rzekę i miejsce, gdzie woda znika pod korzeniem.
  - **Miejsce:** źródło, które już widać na mapie świata na początku rzeki. Bez mapy bohater widzi tylko wodę, z mapą odchyla zasłonę z korzonków.
  - **Zagadka:** komora z kilkoma strumieniami. Płatki spływają tylko jednym z nich; trzy razy idzie się pod prąd za płatkami.
  - **Strażnik źródła:** co trzecią turę zaczyna się leczyć, a mocny cios to przerywa.
  - **Nagroda:** Opatrzenie (Mend). Nie uczy go dziś żaden nauczyciel. Do tego miejsce do odpoczynku i kubek uczonego przy wejściu.
