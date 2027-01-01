# Plan grafiki: co generujemy i w jakiej kolejności

Prolog jest grywalny od intra do planszy „End of Prologue”, ale prawie cała grafika jest tymczasowa
(Ninja Adventure, pierwsze próby z PixelLab). Ten plik to lista grafik do zrobienia na nowo i kolejność
pracy. Pochodzenie obecnych plików: `art/SOURCES.md`. Nowa grafika tymczasowa = nowy wiersz tutaj;
po podmianie wiersz przenosimy do „Gotowe”.

Kierunek (zatwierdzony): ładny, nowoczesny pixel art „na miarę 2026”, jak Octopath Traveler / Sea of Stars:
światło i cienie, pora dnia, cząsteczki, ruch trawy i wody, bogatsze animacje. Intro i ważne sceny
zostają malowane (jak kadry intro).

Koszt podany w **generacjach PixelLab** (abonament: 2000 na miesiąc, stan 2026-12-04: 1880 do 2027-01-01).
Szacunki z cennika narzędzi, bez poprawek; na poprawki liczymy drugie tyle. Każdą generację projektant
zatwierdza osobno (skill `/grafika`: prompt, parametry, koszt, potem „tak”).

## 0. Decyzje przed generowaniem [?]
Do ustalenia raz, na początku, bo od nich zależy cała reszta:
- **Rozmiary:** kafelki 16 px, ekran 480×270 bez zmian; postacie ok. **39 px** wzrostu na płótnie 48 px, w skali nowego bohatera (projektant 2026-12-04); boss większy (64–96 px) [?].
- **Bohater:** ok. 14 lat, kasztanowe włosy, zielono-brązowy strój, czerwony szal ojca (projektant);
  po przeskoku czasowym druga, starsza wersja z tymi samymi znakami (szal, kolory).
- **Paleta:** 54 kolory: 48 z makiety A i domu z B plus 2 jasne zielenie na liście, kremowy tynk i 2 kolory szyb domu (`art/concepts/style/palette.png`, `.hex`); przemalowanie: `tools/art/remap_to_palette.py`;
  brakuje niebieskich (woda, niebo) i odcieni skóry, dopiszemy je przy wodzie i postaciach [?].
  Do kafelków i obiektów podajemy makietę A jako obraz stylu (`style_image_url`) [?].
- **Wzorzec stylu:** nowy bohater jest wzorcem dla PixelLab (referencja stylu przy każdej kolejnej postaci) [?].
- **Kontur i cieniowanie:** ciemny, kolorowy kontur (nie czysto czarny), cieniowanie 3–4 tony, światło
  z lewej u góry [?].

## 1. Bohater (wzorzec stylu) — najpierw
| Co | Teraz | Co zrobić | Narzędzie | Koszt |
|---|---|---|---|---|
| Grafika koncepcyjna bohatera | **gotowe:** wariant A (`art/concepts/hero/hero_A1.jpeg`) | — | poza PixelLab | 0 |
| Bohater na mapie | **gotowe:** „Toweris Hero A”, Pro z koncepcji, 8 kierunków, 39 px; bez broni (2026-12-10: zostaje, w widoku z przodu końce szalika schowane za plecy skryptem `tools/art/tuck_scarf_tails.py`) | później wariant z liną u pasa i animacja przeskoku na linie | `create_character` (pro), `animate_character` | 0 |
| Postać w zakładce Ekwipunek | bohater z mapy (`idle_south` ×2), stoi bez oddechu (projektant 2026-12-10); **gotowe: warstwy w kodzie** (`GearLayers`), warstwa siekiery (`assets/sprites/hero/gear/axe_south.png`, 6 generacji, 2026-12-10) | **2026-12-17:** warstwy czapki, kurtki, butów i tarczy (24 gen.); przypinka bez warstwy na postaci (za mała), tylko ikona; kolejne warstwy dla każdej nowej rzeczy; kierunek south, slot PixelLab np. `head`, `top`, `shoes`, `hands` | `character_equipment` `make_item` | 6 za rzecz |
| Animacje bohatera | **gotowe: chód** (4 kierunki, 6 klatek, 7 generacji); oddech odrzucony (2026-12-10: szablon PixelLab `breathing-idle` zmieniał postać, 4 generacje wydane; ręczny też odrzucony, bohater stoi) | — | `animate_character` | 4 (wydane) |
| Rywal w walce ze Starym Odyńcem | jedna klatka na kierunek (`npc_swordsman`), smugi z kodu (`GuestFighter`) | bieg i cios mieczem w prawo i lewo (id w `art/SOURCES.md`), potem podpiąć w `scenes/battle/guests/rival.tscn` jako `battle_frames` | `animate_character` | ok. 4, od 1.01.2027 |
| Asebi (drugi bohater drużyny) | tymczasowo jeden z kandydatów w tle stolicy (`candidates/teal_boy`), jedna klatka na kierunek, bez chodu i ruchów walki; igła z gradientu w kodzie, „Drętwe igły” to przebarwiony efekt Osłabienia, igły bez ikony | własna postać i portret; chód, rzut, czar, trafienie, obrona, upadek, radość; ikona igieł, pocisk, własny efekt Drętwych igieł (`vfx_workbench`); potem podpiąć w `data/sprites/asebi_frames.tres` i `scenes/battle/party/asebi.tscn` | `create_character` pro, `animate_character`, `vfx_workbench` | do sprawdzenia, od 1.01.2027 |
| Kandydaci z prób egzaminu (młot, czerwony kaptur) | przebarwieni mieszkańcy z tła stolicy (`candidates/green_shirt`, `candidates/red_hood`), jedna klatka, bez broni i ruchów; strzała to ta sama igła z gradientu | dwie własne postacie z bronią; zamach młotem i cios, skok z nożem, napięcie łuku i strzał, trafienie, upadek; pocisk strzały, ikona łuku nad głową | `create_character` pro, `animate_character` | do sprawdzenia, od 1.01.2027 |
| Higan, etap 2 (stolica) | szermierz przerobiony skryptem, chód z 2 klatek tylko w dół | nowa postać i portret: siwe rozpuszczone włosy, cienie pod oczami, jedno czerwone oko, czerwona żyłka na dłoni; chód; kolejne etapy według `docs/03-swiat.md` | `create_character` pro, `create_portrait_character`, `animate_character` | do sprawdzenia, od 1.01.2027 |
| Stolica (koniec dema) | domy z Erabary i Kohaku, bruk i kandydaci przebarwieni skryptem | własne kamienice, brama albo mury, bruk, 4–6 kandydatów | `create_map_object`, `create_topdown_tileset`, `create_character` | do sprawdzenia, od 1.01.2027 |
| Wakaba, Gildia i plac egzaminu | domy, budynek Gildii, mieszkańcy, sala, dzwon, girlandy liści i ring ze ściętego korzenia złożone skryptami z gotowych grafik (`tools/art/make_wakaba.py`, `make_guild_room.py`) | własne kamienice i budynek Gildii, dzwon z drewna Hanataki, sala, mieszkańcy i 6–8 kandydatów, trybuny | `create_map_object`, `create_room`, `create_character` | do sprawdzenia, od 1.01.2027 |
| Bohater w walce | **w grze 2026-12-26:** cios, trafienie, rzucanie czaru, obrona, upadek (3 kierunki), radość; siekiera w ręku przez całą walkę; własny efekt każdej z 14 umiejętności | każda nowa broń: komplet ruchów (ok. 116 gen.); każda nowa umiejętność: efekt w `vfx_workbench` (0 gen.) | `edit_animation`, `animate_character`, `vfx_workbench` | 40 (wydane) |
| Bohater śpiący w łóżku | brak (stoi przy łóżku) | jedna klatka do pierwszej sceny po intro | `create_character_state` | 1 |
| Ikona mikstury leczenia | brak (w Plecaku bez obrazka) | ikona do `data/items/potion.tres` przed sklepem (etap 2) | `create_map_object` | 1 |
| Ikona kamienia do rzucania | brak | ikona do przedmiotu „kamień” (sklep, etap 2) | `create_map_object` | 1 |

## 2. Próbka stylu: okolica domu (jeden ekran) — ustala wygląd całej gry
Najpierw tani podgląd całego ekranu jako obrazek (jak ma wyglądać), dopiero po akceptacji kafelki i obiekty.
| Co | Teraz | Co zrobić | Narzędzie | Koszt |
|---|---|---|---|---|
| Podgląd ekranu przed domem | **gotowe:** wybrana makieta A z domem z B (`art/concepts/style/`) | — | `create_image_pro_flash` | 27 |
| Teren: trawa ↔ ścieżka | **w grze:** `assets/tiles/grass_path.png` + `data/tiles/grass_path_wang.tres` (kafelki Wang na mapie przed domem) | — | `create_topdown_tileset` (pro) | 15 |
| Teren: trawa ↔ woda, trawa ↔ skałki | Ninja Adventure | jak wyżej (woda i skałki są też przy wiosce) | `create_topdown_tileset` | 30 |
| Drzewa, krzaki, kwiaty, kamienie | **w grze:** mapa przed domem i las (sceny `scenes/world/objects/nature/`, cienie `DropShadow`) | — | `create_map_object` | 10 |
| Dom bohatera z zewnątrz | **gotowe:** dom A w skali bohatera (drzwi ok. 37 px), wersja z otwartymi drzwiami (`assets/objects/home/house*.png`); **w grze**, drzwi otwierają się przy wejściu i zamykają za bohaterem (`Door`) | — | `create_map_object` + `inpaint_image_pro_flash` | 15 |
| Pieniek z siekierą, stos drewna | **gotowe:** `stump`, `stump_axe` (ta sama grafika z wbitą siekierą), `woodpile`; **w grze**, po wzięciu siekiery `stump_axe` → `stump` | — | `create_map_object` + `inpaint_image_pro_flash` | 7 |
| Światło i pora dnia | **w grze:** ciepłe światło dnia, poświata słońca, cienie chmur (`OutdoorAmbience`) | później: pora dnia i światła z mapami normalnych | `create_normal_map` (0,1 szt.) | ok. 3 |
| Cząsteczki, kołysanie trawy, poświata | **w grze:** pyłki w powietrzu, kołysanie drzew, krzaków, trawy i kwiatów (`shaders/wind_sway.gdshader`) | — | — | 0 |

## 3. Dom w środku (pokój bohatera, salon z kuchnią, pokój mamy, łazienka)
| Co | Teraz | Co zrobić | Narzędzie | Koszt |
|---|---|---|---|---|
| Pokój bohatera (piętro) | **w grze:** `create_room` z wyciętymi meblami (`assets/rooms/hero_room/`, mapa z `tools/maps/build_hero_room.gd`) | — | `create_room` + `cut_out_room_furniture` | 30 (wydane) |
| Parter: kuchnia z salonem | **w grze:** `create_room` w stylu pokoju bohatera (`assets/rooms/house_ground/`, mapa z `tools/maps/build_house_ground.gd`); drzwi do pokoju mamy namalowane, zamknięte | pokój mamy i łazienka później | `create_room` + `cut_out_room_furniture` | 30 (wydane) |
| Mama | **w grze:** pro w stylu bohatera, 38 px, 8 kierunków | oddech w miejscu | `animate_character` | ok. 4 |

## 4. Las
| Co | Teraz | Co zrobić | Narzędzie | Koszt |
|---|---|---|---|---|
| Teren lasu | **w grze:** kafelki i obiekty z kroku 2, polany przy kłodach, szczelny brzeg (`tools/maps/build_forest.gd`) | — | (kafelki z kroku 2) | 0 |
| Zwalona kłoda | **w grze:** `assets/objects/forest/fallen_log.png` (porąbana znika, osobny stan niepotrzebny) | — | `create_map_object` | 1 |
| ~~Slime~~ | zrobione 2026-12-04: nowy turkusowy slime + skok w miejscu (`animate_image`) | zostały ewentualnie kierunki | | 6 (wydane) |
| ~~King Slime~~ | zrobione 2026-12-04: lądowanie z zasadzki (`animate_image`), oddech i połysk pancerza w kodzie | ewentualnie prawdziwa animacja oddechu | | 1 (wydana) |

## 5. Walka
| Co | Teraz | Co zrobić | Narzędzie | Koszt |
|---|---|---|---|---|
| Tło walki w lesie | dwa kolorowe prostokąty | tło 480×190: las, polana, niebo | `create_image_pro_flash` | ok. 2 |
| Efekty ciosów | błysk sprite'a w kodzie | cięcie, Cleave, odbicie od pancerza, pęknięcie pancerza | `vfx_workbench` | 0 |

## 6. Interfejs
| Co | Teraz | Co zrobić | Narzędzie | Koszt |
|---|---|---|---|---|
| Ramki okienek | **w grze:** styl „Zielnik” (`ui_style.gd`): duże okna w ramce z pąkami (`assets/ui/window/frame.png`, 20 gen. wydane), małe papier z cienką zieloną ramką w kodzie | zakładka z imieniem jako liść, kursor-pąk (zamknięty/otwarty), wskaźnik „dalej” | `create_image_pro` wg `art/concepts/ui/herbarium.jpeg` | ok. 10 |
| Płatki kwiatu walki | **w grze:** 5 płatków komend i środek kwiatu „Zielnik” (`assets/ui/flower/petal_*.png`, 20 gen. wydane), wybrany ze złotym obrysem (shader `petal_outline`) | zamknięty pąk w tym stylu (drugiego kwiatu nie ma, decyzja 2026-12-06); płatek Ekwipunku (`petal_equip.png` tymczasowy: dawny płatek Ucieczki z dorysowanym napierśnikiem) | `create_1_direction_object` 32 px | 10 |
| Czcionka | **w grze:** m6x11plus (Daniel Linssen, `assets/fonts/`), rozmiar 18 = 1:1, wybrana 2026-12-09 | nic (ewentualnie własna czcionka później) | – | 0 |
| Ikony przedmiotów | siekiera z Ninja Adventure, drewno bez ikony | ikony 16 px: siekiera, drewno (później mikstura, kamień) | `create_image_pixen` | 2 |
| Sylwetka w zakładce Ekwipunek | **w grze:** `assets/ui/gear/silhouette.png` (PixelLab, 7 gen. wydanych), spłaszczona do jednego koloru i barwiona w kodzie; obok sylwetka liścia pod ramką Przypinki (`leaf_silhouette.png`, 1 gen.; mały kolorowy liść 1 gen. czeka w `art/pixellab/badge_leaf/`) | nic; ewentualnie zarysy w innych pustych ramkach (hełm, zbroja, ...) 16 px | `create_image_pixen` | 5 |

## 7. Zestaw „wioska, potwory, Studnia” (2026-12-17, wydane ok. 270 gen.)
Wygenerowane przed przerwą świąteczną, jeszcze nie na mapach (pochodzenie: `art/SOURCES.md`).
| Co | Teraz | Co zrobić | Narzędzie | Koszt |
|---|---|---|---|---|
| Wioska Erabara: domy, sklep, studnia, płot, beczki, wóz, latarnia | **wygenerowane** w `assets/objects/village/` | mostek i drogowskaz (puste strzałki) gotowe; złożyć mapę wioski | – | 0 |
| Woda ↔ trawa, skała ↔ trawa | **wygenerowane** w `assets/tiles/` | przemalować trawę na paletę, złożyć na mapie wioski i skałek | `remap_to_palette.py` | 0 |
| Mieszkańcy: starzec ze sklepu, kobieta, drwal, chłopiec, myśliwy | **wygenerowane** 8 kierunków, w grze 4 | animacja oddechu/chodu (opcjonalnie), dialogi i mapa wioski | `animate_character` | do wyceny |
| Wnętrze sklepu starca i dom mieszkańca | **wygenerowane** `assets/rooms/shop/` (kamienna podłoga, drewniane ściany, dywan) i `assets/rooms/cottage/` (kremowe ściany, kratka) | mapy z `tools/maps` (jak parter), starzec za ladą | – | 0 |
| Potwory regionu: dzik, grzyb, wilk, chrząszcz, nietoperz, pniak | **wygenerowane** 48 px, tylko south | **gotowe:** oddech/kołysanie (9 klatek, `assets/sprites/monster_*/idle/`, 6 gen.); zostaje podpiąć w walce, trafienie, warianty żywiołów shaderem | `animate_image` | 1 za animację |
| Tło walki | niepotrzebne: walka na mapie jako arena (decyzja 2026-12-05); obraz polany z Hanataką leży w `art/pixellab/battle_bg/` (15 gen. wydane niepotrzebnie) | – | – | 0 |
| Drzewo, poziom 1 „las w drzewie” (Studnię zastąpiło Drzewo, `docs/01-one-pager.md`) | **wygenerowane** kafelki podłoga↔kora w `assets/tiles/tree_wall.png` (30 gen.); kafelki „Studni” (45 gen.) to pomyłka, zostają w `art/pixellab/well_dungeon/` | płaska podłoga z mchem, korzenie, grzyby, światło, boss piętra (do zaprojektowania z projektantem) | `create_topdown_tileset`, `create_map_object` | do wyceny |
| Portrety w dialogach | **w grze 2026-12-26:** wszyscy ludzie, którzy mówią; bohater ma też 3 miny | miny mamy i mieszkańców w razie potrzeby | `create_portrait_character`, `edit_image` (mina) | 15 za portret, 10 za minę |

## Razem dla prologu
Ok. **200 generacji** bez poprawek, ok. **400** z poprawkami, czyli mieści się w obecnym miesiącu (1880).
Muzyka i dźwięki z PixelLab wymagają wyższego planu (Tier 2), więc robi je kod: `tools/audio/`.

## Jak pracujemy przy każdej grafice
1. Prompt i parametry (`/grafika`), projektant zatwierdza koszt.
2. Generowanie, podgląd powiększony, poprawka albo akceptacja.
3. Podmiana w grze, `/zagraj-test` ze zrzutem ekranu.
4. Wiersz w `art/SOURCES.md` (id z PixelLab), wiersz tutaj przenosimy do „Gotowe”.
5. Gdy zniknie ostatnia grafika Ninja Adventure z danego zestawu, usuwamy jej plik z `assets/tiles/`.

## Później (po prologu)
- Wioska Erabara (szkic: `art/concepts/erabara/plan_01.png`): domy, sklep, studnia, strumień z mostkiem,
  skałki; starzec ze sklepu i mieszkańcy.
- Ilustracje ważnych scen (malowane jak intro), np. koniec prologu.

## Gotowe
- Kadry intro i logo TOWERIS (`assets/intro/`): malowane, zatwierdzone.

## 8. Mapa świata, staw, skałki (2026-12-22, wydane ok. 15 gen.; 2026-12-23 teren i pień, ok. 97 gen.)
**2026-12-23 w grze:** kafelki morza, korzeni, lasu, klifów, śniegu i pustkowia (`assets/tiles/*_grass.png`), nowy pień
Hanataki, chmury, tunel pod korzeniem, źródło. Zostało: bagno jako osobny teren, ikona stolicy, animacja morza.
**W grze:** mały bohater z chodem, ikony wioski, lasu i gór, Hanataka, pomost, głazy i skała do wspinaczki.
Zostało: przemalowanie nowych obiektów na paletę gry (różowego i szarości trzeba do niej dopisać) [?],
ikona miasteczka (etap 4), narożniki klifu (dziś tylko prosta ściana na skałkach), animacja wody.

**2026-12-26, w grze: nowy wygląd mapy świata** (zatwierdzony, start `-- --world`, 71 gen.): wypukłe korzenie z korą, łańcuchy
gór, lasy z pojedynczych drzew, odcienie trawy, ruiny, kwitnące drzewo, żywa woda. Źródło, Kohaku,
wioska z polami i trzy pasma gór krainy 1 są wmalowane w teren (inpaint), nie doklejone. Zostało: pasma gór poza krainą 1.
**W grze:** korzeń i wejście do sztolni w Kohaku w tym samym stylu (18 gen.); skały w Kohaku (24 gen. z poprawką). Skały w Erabarze, lesie, nad stawem,
na skałkach i przy domu maluje w całości kod (`tools/art/paint_places.py`, 0 gen.). Śniegi, pustkowie i mokradła zostają na później.

## 9. Kohaku (2026-12-24)
**W grze, nowa grafika:** 15 mieszkańców i zwierzęta z chodem, Sztygar, karczmarka, Bursztyniarka, karczma z zewnątrz
i w środku, plac przed sztolnią, kafelki sztolni, żyły, Stary Odyniec z oddechem, ciosy 7 potworów, 10 portretów w rozmowach.
Do tego 3 własne domy, drzewa żywiczne i ikona paczki.
Zostało: korzeń w skali miasteczka i wylot tunelu (dziś kafelki z mapy świata).

## 10. Plan wydania generacji do zera (reset 2027-01-01)
Projektant 2026-12-24: wolno wydawać bez osobnych pytań, do 1 stycznia ma zostać 0. Kolejność [?]: najpierw to,
co widać w grze najczęściej, na koniec tanie rzeczy po 1 generacji. Rezerwa na powtórki jest w każdym dniu.
| Dzień | Co | Gen. (z poprawkami) |
|---|---|---|
| 25.12 | Korzeń i wylot tunelu w skali Kohaku, ikony mikstury, kamienia i drewna | ok. 30 |
| ~~26.12~~ | **zrobione:** trafienie i pokonanie 9 potworów oraz ruchy bohatera w walce (z planu na 27.12) | wydane 39 |
| 27.12 | **zrobione 26.12:** portret bohatera z 3 minami | 30 (wydane) |
| 28.12 | **zrobione 26.12:** portrety wszystkich 12 mieszkańców, którzy ich nie mieli | 180 (wydane) |
| 29.12 | Droga do stolicy: brama, mury, kafelki bruku, 4 domy | ok. 110 |
| 30.12 | Gildia Cruxerów: wnętrze z meblami, egzaminator i 4 kandydatów z chodem i portretami | ok. 140 |
| 31.12 | Reszta: potwory następnego regionu, rekwizyty po 1 gen. aż do zera | reszta |

Stolica i gildia zależą od decyzji o fabule (nazwa, wygląd, egzamin). Bez nich te dni zajmą potwory i tła następnego regionu.

## 11. Wyjątkowe postacie (projektant, 2026-12-27) — pierwsze po resecie 2027-01-01
Nikt nie może wyglądać jak bohater w innych kolorach: inna sylwetka, fryzura i strój.
| Co | Teraz | Co zrobić |
|---|---|---|
| Chłopiec z Kohaku | przeróbka skryptem (kaszkiet, rude włosy) | nowa postać z chodem i portretem, wyraźnie młodsza od bohatera |
| Mieszkaniec przy studni w Erabarze | brązowe włosy i budowa jak u bohatera | nowa postać: starszy, szerszy, z brodą |
| Dziecko w Erabarze | budowa i fryzura jak u bohatera | nowa postać: dużo niższa |
| Kandydaci w obozie (brodaty, z łukiem, dziecko górnika) | przebarwieni mieszkańcy Erabary i Kohaku | trzy nowe postacie z portretami; najpierw brodaty, bo ma ważną scenę |
| Dziewczyna w kapturze w pojedynku | stoi nieruchomo (jedna klatka) | animacje: postawa, cios, zbieranie cienia, wielki cios z cieniem całego obozu, trafienie |
| Namioty i czerwony płatek | narysowane skryptem | 2–3 namioty w stylu gry, płatek czerwonej lilii pajęczej |
| Rzeźba i skrzynie w ruinach | zwykły głaz, skrzynia ze sztolni | płyta z kręgiem ludzi i kwiatem o pazurach, stara kamienna skrzynia, złamane kolumny |
| Suzu | portret chłopca z Kohaku przebarwiony skryptem, postać z tła stolicy | własna postać i portret (zniknie w części 2, więc ma być zapamiętany) |

**Kolejność po resecie 1 stycznia [?]** (27.12 zostało 0 z 2000 generacji):
1. Dziewczyna w kapturze: animacje pojedynku.
2. Brodaty kandydat, potem dwoje pozostałych kandydatów, z chodem i portretami.
3. Chłopiec z Kohaku, mieszkaniec przy studni i dziecko z Erabary.
4. Namioty, czerwony płatek, rzeźba z ruin.

## 12. Egzamin, części 2 i 3 (tymczasowe z kodu, do wygenerowania po 2027-01-01) [?]
| Co | Teraz | Do zrobienia |
|---|---|---|
| Chód Asebiego | 4 klatki z kodu | animacja PixelLab |
| Schowek w labiryncie | skrzynka z bursztynem | własna grafika |
| Strażnik, ćma, korzonek | malowane kodem | potwory PixelLab |

## 13. Trakt do Wakaby (tymczasowe z istniejących grafik, do wygenerowania w poniedziałek 2027-01-04) [?]
| Co | Teraz | Do zrobienia |
|---|---|---|
| Herbaciarnia | chata kryta strzechą z Erabary, beczki i latarnia | własny domek z daszkiem, czajnikiem i czarkami |
| Herbaciarka | postać i portret babci z Erabary | własna postać i portret |
| Dawny kandydat | fioletowa koszula bez chodu (jak brodaty kandydat z obozu) | własna postać i portret kogoś starszego, bez kwiatu |
| Ławka herbaciarni, tablica Gildii | ławka i tablica z Erabary | ławka z czarkami, tablica z godłem Gildii |
| Słupek latarnika i drogowskaz | ten sam drogowskaz | kamienny słupek z wyrytą rymowanką |
| Skrzynka latarnika | skrzynia z ruin | żelazna skrzynka z latarenką |
| Kandydaci w drodze | mieszkańcy stolicy z Wakaby | 2–3 własne postacie z tobołkami |
| Skały przy trakcie | malowane kodem (`paint_places.py road`) | — (chyba że projektant chce inaczej) |

Po uwagach z 2027-01-01 (narysowane kodem, do poprawienia przy okazji) [?]:
- otwarta skrzynia (`assets/objects/hollow/journal_chest_open.png`),
- ikona skórzanej czapki (`assets/items/leather_cap.png`),
- dłuższy most na mapie świata (`assets/objects/world/bridge.png`, sklejony z mostu z wioski),
- brama po drugiej stronie korzenia na mapie świata (sam łuk z `root_gate.png`, `_arch_only` w `places.py`),
- herbaciarka (`assets/sprites/npc_road_tea_woman/`, przemalowana babcia) i człowiek bez kwiatu (`candidates/grey_shirt_*`, przemalowany brodacz).
- Komora Higana (koniec dema): tymczasowo obraz labiryntu 3, stojące sprite'y Suzu i Toriki, pnącza z prostokątów, lilia z czterech płatków. Do zrobienia: własny kadr (PixelLab albo Gemini).
