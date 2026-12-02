---
name: decyzja
description: Dopisuje decyzję projektową do docs/02-decyzje.md (z datą i autorem) albo zatwierdza propozycję AI oznaczoną [?]. Używaj, gdy projektant podejmie decyzję, zatwierdzi lub odrzuci propozycję, albo pojawi się nowe otwarte pytanie.
---

# /decyzja: dziennik decyzji Toweris

Plik: `docs/02-decyzje.md`. Zawsze przeczytaj go w całości przed edycją.

## Format
- Sekcje datowane `## RRRR-MM-DD` (dzisiejsza data; jeśli sekcja z dzisiaj istnieje, dopisz do niej, nie twórz drugiej).
- Jeden punkt = jedna decyzja, jedno zdanie, na końcu autor w nawiasie:
  - `(projektant)` – decyzja użytkownika,
  - `[?] (propozycja AI)` – propozycja AI czekająca na zatwierdzenie.
- Sekcja `## Otwarte pytania` zawsze zostaje na końcu pliku.

## Co robić w zależności od argumentu
1. **Nowa decyzja projektanta** → dopisz punkt `(projektant)` do sekcji z dzisiaj.
2. **Projektant zatwierdza propozycję `[?]`** → w starym wpisie usuń `[?]` i zmień autora na `(propozycja AI, zatwierdzona RRRR-MM-DD)`. Usuń `[?]` także w innych dokumentach, gdzie ta propozycja występuje (np. `docs/01-one-pager.md`; sprawdź grepem `\[\?\]`).
3. **Projektant odrzuca propozycję** → przekreśl ją `~~…~~` i dopisz `odrzucone RRRR-MM-DD`; jeśli w zamian wybrał coś innego, dodaj to jako nową decyzję.
4. **Decyzja zamyka otwarte pytanie** → usuń pytanie z listy „Otwarte pytania”.
5. **Nowe pytanie** → dopisz je do „Otwarte pytania”.

## Zasady
- Pisz po polsku, krótko, bez lania wody.
- Nie wymyślaj decyzji za projektanta; jeśli nie wiadomo, czy to decyzja, czy propozycja, zapytaj.
- Na koniec pokaż projektantowi dodane/zmienione linijki (nie cały plik).
