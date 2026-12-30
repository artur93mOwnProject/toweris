# Plan: od stolicy do końca pierwszego poziomu Hanataki

Wszystko z `[?]` to propozycje AI (2026-12-30), czekają na projektanta. Po decyzji przechodzą do `02-decyzje.md`.

## Decyzje fabularne
1. [?] **Stolica: Wakaba** (jap. *młode liście*): miasto u stóp Hanataki, do którego co roku schodzą się młodzi po swój Liść.
2. [?] **Przeskok o 2–3 lata: po pierwszym poziomie drzewa**, jako koniec rozdziału. Do tego czasu bohater ma 14 lat.
3. **Przyjaciel z egzaminu to chłopak** (projektant, 2026-12-30). [?] **Asebi**, w wieku bohatera, z klanu o trującym kwiecie z białymi
   dzwonkami (pieris). Równie żywy jak bohater, żartuje ze wszystkiego, tylko o rodzinie milczy. Poznajemy go w kolejce na egzamin, gdy
   ktoś śmieje się z szala bohatera. Walczy szybko, igłami, i osłabia wrogów (płatek Cierń), więc uzupełnia bohatera.
   [?] Wygląd: czarne, rozczochrane włosy z jednym białym pasmem, luźny fioletowy płaszcz, białe dzwonki przy szalu.
   [?] Tajemnica na później: jego klan wie coś o dawnych kradzieżach bloomów (rzeźba w ruinach).
   [?] **Dziewczyna w kapturze** zostaje silną kandydatką, osobną postacią; dostaje imię Torika.
4. [?] **Część 1, Wakaba:** każdy uderza w dzwon z drewna Hanataki, a głos dzwonu mierzy siłę. U bohatera dzwon milczy, a odzywa się
   dopiero, gdy ten odchodzi. Asebi ledwo go dotyka, a dzwon huczy; chłopak udaje, że to przypadek. Potem dwie walki z kandydatami; odpada połowa.
5. [?] **Część 2, labirynt w korzeniach:** w parach, jedna noc. Zagadki dla dwojga i spotkanie z parą w kłopotach: pomóc czy iść dalej.
   Kto wróci bez partnera, odpada.
6. [?] **Część 3, u drzwi Hanataki:** każda para dostaje jeden Liść i ma zdecydować, komu się należy. Zdają ci, którzy nie chcą go
   zabrać drugiemu; wtedy dostają oba.
7. [?] **Higan na egzaminie** zdaje i jest uprzejmy. W części 2 znika partner Toriki, zostaje czerwony płatek. Nikt nie łączy tego
   z Higanem. Torika wraca sama, więc odpada i zaczyna szukać sprawcy na własną rękę. Wygląd bez zmian względem stolicy.
8. [?] **Poziom 1, „Las w pniu”:** wydrążony pień z grzybami wielkimi jak domy i świetlikami. Nasiona w świetle wyrastają w mosty i drabiny.
   Trzy piętra: łatwe walki, zagadki, droga do bossa.
9. [?] **Boss: Kabuto, wielki żuk rohatyniec** z szalami poległych Cruxerów na rogu. Pancerz pęka tylko po dobrej odpowiedzi na zapowiedziany
   cios. Zostawia Rosę Hanataki: bloom przechodzi z nasiona w kiełek.
10. [?] **Pierwsza strona dziennika taty** leży za bossem, przy jego znaku. Wynika z niej, że nie wspinał się sam, ale imię towarzysza jest wydarte.
11. [?] **Amulet Tomy** zwalnia miejsce Przypinki i zostaje pamiątką ze stałą małą premią. Przypinka czeka na Liść.

## Podział pracy
Każdy agent: własna sesja, własna kopia projektu (worktree) i gałąź, na której sam commituje (projektant pozwolił, 2026-12-30). `main` i push należą do projektanta.

| Etap | Mapy | Walka | Fabuła |
| --- | --- | --- | --- |
| A | Wakaba, Gildia, arena | Asebi w drużynie, walki kandydatów | po mapach: część 1 |
| B | labirynt, drzwi Hanataki | umiejętności i zagadki dla dwojga | po mapach: części 2 i 3, licencja |
| C | trzy piętra „Lasu w pniu” | potwory, Kabuto, etap kiełka | po mapach: strona dziennika, koniec rozdziału |

- Fabuła rusza po scaleniu map z danego etapu. Po każdym etapie: scalenie, testy, przejście botem, ocena projektanta. Dopiero potem kolejny etap.
- Dokumentów nie zmieniają agenci, tylko sesja prowadząca. Nowe teksty dopisują na końcu `locale/translations.csv`.
- Agent nie wydaje generacji PixelLab i nie zmienia decyzji; gdy czegoś brakuje, pyta sesję prowadzącą.
- Demo zostaje bez zmian i kończy się tam, gdzie teraz.
