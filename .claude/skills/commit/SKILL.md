---
name: commit
description: Przygotowuje komendy git dla projektanta (git add z konkretnymi plikami + treść commita po angielsku) i sprawdza zmiany pod kątem danych wrażliwych. Sam nigdy nie commituje ani nie pushuje. Używaj na koniec pracy lub gdy projektant prosi o commit.
---

# /commit: gotowe komendy git (bez wykonywania)

**Projektant sam robi commity i push. NIGDY nie uruchamiaj `git add`, `git commit` ani `git push`.** Tylko czytasz stan repo i podajesz komendy.

## Kroki
1. `git status --porcelain` i `git diff` (plus `git diff --stat`) – zobacz, co się zmieniło. Nowe nieśledzone pliki przejrzyj (`cat`/`head`; obrazy tylko po nazwie i rozmiarze).
2. **Sprawdzenie danych wrażliwych** – szukaj w zmienionych plikach:
   - kluczy API, tokenów, haseł (`grep -nEi 'api[_-]?key|token|secret|password|bearer|sk-[a-z0-9]'`),
   - plików `.env`, `*.pem`, `*.key`, `credentials*`, `.claude/settings.local.json`,
   - adresów e-mail i ścieżek z nazwą użytkownika (`/Users/...`),
   - kluczy PixelLab i innych serwisów.
   Identyfikatory postaci PixelLab (UUID w `art/SOURCES.md`) nie są tajne.
   Jeśli coś znajdziesz: wypisz plik i linię, nie podawaj komendy dla tego pliku i zaproponuj dopisanie do `.gitignore`.
3. Sprawdź, czy nie trafiają śmieci: `.godot/`, `*.tmp`, `.DS_Store` (powinny być w `.gitignore`). Pliki `*.import` Godota **commitujemy**.
4. Jeśli zmiany dotyczą różnych rzeczy, zaproponuj kilka osobnych commitów.

## Format odpowiedzi
Każda komenda w osobnym bloku ```bash, w kolejności wykonania:

```bash
git add path/one path/two
```

```bash
git commit -m "Add hero walking animation"
```

```bash
git push
```

- Treść commita: po angielsku, tryb rozkazujący (Add/Fix/Update/Remove…), do ~60 znaków w pierwszej linii; jeśli trzeba, druga linia po pustej z krótkim opisem (wtedy użyj kilku `-m`).
- Nigdy `git add .` ani `git add -A` – zawsze konkretne pliki/katalogi.
- Na końcu jedno zdanie: „Dane wrażliwe: brak” albo lista problemów.
