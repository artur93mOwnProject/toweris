# Nocna praca 2026-12-24

Na starcie drzewo gita było czyste: porażka, lekcja Cięcia i ikony są już w commicie `25ac9ea`. Wszystko niżej to nowe zmiany. Nic nie jest zacommitowane. Testy: 583/583.

## Co zrobione
**1. Balans.** Nowe `tools/sim_battle.gd` rozgrywa tysiące walk na prawdziwych regułach (cztery style gry, poziomy 1–4, droga bez leczenia, ogień).

| Walka od pełnego HP | przed | po |
|---|---|---|
| King Slime, poziom 2, samo klikanie | 13% wygranych | 1% |
| King Slime, poziom 3, samo klikanie | 96% | 36% |
| King Slime, poziom 3, spam Cleave | 75% | 28% |
| King Slime, poziom 2–4, czytanie zamiarów | 100% | 100% |
| Dzik, poziom 2, spam Cleave: stracone HP | 9,0 | 12,2 |
| Dzik, poziom 2, czytanie + Cleave: stracone HP | 5,9 | 7,1 |

**2. Przejście gry.** Działa: nowa gra, zasadzka króla, zakończenie u mamy, porażka (53 → 43 zł, pełne HP, strażnik wraca), ikony zamiarów, teksty walki po angielsku i polsku. Poprawione:
- samouczek mówił, że po porażce wracasz na początek mapy,
- ikona zamiaru przy grupie wyglądała jak ikona sąsiada; teraz jest nad głową potwora,
- długi opis ciosu z ogniem wychodził po polsku poza ramkę w zakładce Kwiat (usunięty pusty wiersz przed opisem).

**3. Ogień (przerobiony po uwagach projektanta).** Bohater od początku gry zna Ember Slash (Żarowe cięcie): zawsze ogień, 5 SP, bez broni. Klawisza T nie ma. Płomień widać na liście, karcie i w kwiecie, a trafienie ma ognisty błysk i iskry.

| Spam jednej umiejętności, poziom 2: stracone HP | Cleave | Ember Slash |
|---|---|---|
| Grzybek (słaby) | 1,3 | 1,1 |
| Dzik | 12,1 | 11,1 |
| Dwa slime'y (odporne) | 8,9 | 16,2 |

Z królem spam ognia wygrywa w 1% walk na 2. poziomie i w ok. 32% na 3.

**4. Czytelność.** Karta bohatera pokazuje, ile tur potrwa trucizna.

## Decyzje do zatwierdzenia `[?]`
1. Cleave kosztuje 5 SP (było 4).
2. Twin Cut: moc 1,1 (było 1,4), premia na przełamanego ×1,6 (było ×1,3). Słabszy na co dzień, mocny po przełamaniu.
3. Ember Slash: nazwa, moc 1,4, koszt 5 SP, bez wymaganej broni.
4. Slime odporny na ogień i wodę, słaby na błyskawicę (wcześniej słaby na ogień). Grzybek słaby na ogień. Dzik: Obrona magiczna 3. Król nie jest odporny na ogień.

## Co wiedzieć
- Żadna scena nie mówi jeszcze o bloomie ognia bohatera; widać go tylko w walce i w menu.
- Na mapie świata spam Cleave nadal jest bezpieczny: od 3. poziomu średnio ok. 28 walk z rzędu bez leczenia (było prawie 30, a na 30 kończę liczyć), bo SP wraca po każdej walce, a awans leczy do pełna. Możliwe lekarstwo: po walce wraca tylko część SP. Tego nie liczyłem.
- Król bez użycia Crux (C) jest na styku: czytający wygrywa w 98%, ale traci średnio 31 z 36 HP.
- Ember Slash od ok. 4. poziomu powala zdrowego grzybka jednym ciosem.
- Od 4. poziomu samo klikanie znów pokonuje króla. To 60 PD, czyli dużo dorabiania przed bossem.

## Niesprawdzone
- Pad: testowałem tylko klawiaturę.
- Pełne przejście prologu jednym ciągiem. Sprawdzałem odcinki, każdy od przygotowanego stanu.
- Skill `/zagraj-test` nie opisuje nowych komend testu (`duel`, `intents`, `limit`), bo nie ruszałem `.claude/`. Są w nagłówku `tools/play_test.gd`.

## Do ogrania
Walka z królem od zera (z ogniem, bez Cleave):
```bash
godot --path . -- --boss
```
Trzy potwory naraz, wszystkie umiejętności:
```bash
godot --path . -- --fight
```
Ogień na mapie świata (grzybki i dziki):
```bash
godot --path . -- --village
```
Tabela balansu:
```bash
godot --headless --path . --script res://tools/sim_battle.gd
```

## Commit
```bash
git add data/battlers/boar.tres data/battlers/hero.tres data/battlers/slime.tres data/dev_starts/fight.tres data/dev_starts/kohaku.tres data/dev_starts/village.tres data/skills/cleave.tres data/skills/twin_cut.tres docs/00-canon.md docs/02-decyzje.md docs/04-roadmap.md locale/translations.csv locale/translations.en.translation locale/translations.pl.translation scripts/battle/battle.gd scripts/battle/battle_effects.gd scripts/battle/battle_rules.gd scripts/battle/battler.gd scripts/battle/battler_stats.gd scripts/battle/battler_tag.gd scripts/battle/damage_rules.gd scripts/battle/element.gd scripts/battle/flower_menu.gd scripts/battle/party_card.gd scripts/battle/skill_card.gd scripts/battle/strike_result.gd scripts/save/battler_codec.gd scripts/trade/lesson_offer.gd scripts/ui/menu/flower_page.gd scripts/ui/skill_flower_view.gd scripts/world/floor_map.gd tests/battle/test_balance.gd tests/battle/test_battle_hud.gd tests/battle/test_skill_effects.gd tests/save/save_samples.gd tests/save/test_save_codec.gd tools/play_test.gd data/skills/ember_slash.tres docs/07-nocna-praca.md scripts/battle/element_burst.gd scripts/battle/element_burst.gd.uid scripts/battle/element_mark.gd scripts/battle/element_mark.gd.uid scripts/dev/battle_sim.gd scripts/dev/battle_sim.gd.uid tests/battle/test_bloom_skills.gd tests/battle/test_bloom_skills.gd.uid tools/sim_battle.gd tools/sim_battle.gd.uid
```
```bash
git commit -m "Add innate fire skill, elemental skill rules, battle simulator and retuned skills"
```
