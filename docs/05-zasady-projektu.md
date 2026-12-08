# Toweris: zasady projektu

Wytyczne mechaniki, grafiki i produkcji (projektant, 2026-12-08). Rozmiary, paleta i kontur: kanon (`00-canon.md`)
i `art/TODO.md` mają pierwszeństwo. `[?]` = propozycja AI do zatwierdzenia.

## Długość gry
- Cel 10–15 h; jeśli gra się rozrośnie, nie skracamy jej sztucznie.

## Ekwipunek i sety (etap 2, na start 1–2 sety)
- Set = 3 części: broń/relikt + zbroja + akcesorium.
  - 2 części: bonus do statystyk albo odporność na żywioł/status.
  - 3 części: widoczna w walce aura i zmiana działania wrodzonej zdolności postaci.
- Zdobywanie bez grindu: 1. część z potworów regionu albo skrzyni, 2. za zadanie poboczne lub mini-bossa,
  3. wykuta u kowala z lokalnych materiałów albo ukryta (wskazówka od NPC).
- Przekuwanie u kowala rzadkim surowcem, żeby wczesne sety przydały się do końca gry.
- Później (może wcale): więcej setów (docelowo 2–3 na rozdział), zapisane zestawy ekwipunku przełączane jednym klawiszem.

## Bestiariusz (na Karcie Cruxera)
- Przed walką: rozmowy z NPC (karczmarz, łowca potworów) i księgi odkrywają słabości, zagrożenia i sugerowany set/aurę.
- Po walce: pełne statystyki i informacja, z którego potwora wypada brakująca część setu.

## Grafika: zasady techniczne (już obowiązują)
- Jeden rozmiar piksela na ekranie: kafelki 16 px, postacie ok. 39 px na płótnie 48 px, boss większy (`art/TODO.md`).
- Jedna paleta: `art/concepts/style/palette.hex` (54 kolory), przemalowanie `tools/art/remap_to_palette.py`.
- Filtr Nearest, skalowanie całkowite; eksploracja z góry 3/4, walka zawsze w jednym widoku.
- Obiekty na mapie mają punkt zaczepienia u podstawy i Y-sort na węźle mapy.

## Grafika: 80% modułów, 20% kotwic
Moduły (oszczędzają kredyty PixelLab):
- Potwory: 1 bazowy sprite gatunku, warianty żywiołów shaderem podmiany kolorów z palety (`/shader`).
- Roślinność: kilka bazowych kształtów, różnicowanych odbiciem i lekkim `modulate`.
- Zwykłe budynki: kilka brył + małe szyldy (kufel, kowadło, mikstura) i kolory dachów; wnętrza z jednego zestawu mebli.
- Zwykli NPC: 3–4 bazy + warstwy włosów i płaszczy w różnych kolorach.
- Ikony ekwipunku: kilka bazowych kształtów w neutralnej stali, rozróżnianych poświatą i ikoną żywiołu.

Kotwice (generowane osobno, z odniesieniem stylu do bohatera i paletą):
- Drużyna i kluczowi NPC (zleceniodawcy, łowca potworów, kowal): własne sprite'y i portrety dialogowe.
- Ważne miejsca: główna karczma, ołtarze i kuźnie setów, wejścia do legowisk bossów.
- Areny bossów: własne tło walki pasujące do żywiołu bossa.

## Promocja (później, po etapie 2)
- Krótkie klipy 10–15 s pokazujące mechanikę (np. set → aura → zmiana zdolności w walce): TikTok, Shorts, X, Reddit.
- Darmowy wycinek gry na Itch.io (mała lokacja, 1–2 sety, boss, bestiariusz) dla opinii, potem karta Steam
  (okładka od ilustratora, uczciwa informacja o AI) i demo na Steam Next Fest.
