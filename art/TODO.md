# Grafiki do zrobienia na nowo

Grafiki tymczasowe albo „na razie wystarczą”, do podmiany, gdy ustalimy nowoczesny styl pixel artu
(próbka stylu na mapie domu, zob. `docs/04-roadmap.md`). Pochodzenie obecnych plików: `art/SOURCES.md`.
Każda nowa grafika tymczasowa dostaje tu wiersz; po podmianie wiersz usuwamy.

Priorytet: **1** = widać ciągle (bohater, mapy), **2** = ważne sceny, **3** = drobiazgi.

## Postacie
| Co | Plik | Teraz | Czego brakuje | Priorytet |
|---|---|---|---|---|
| Bohater | `assets/sprites/hero/*` | PixelLab, 4 kierunki, z mieczem i tarczą | nowy wygląd z grafik koncepcyjnych, bez broni (broń z ekwipunku), animacja chodu, grafika śpiącego w łóżku | 1 |
| Mama | `assets/sprites/mom/*` | PixelLab tryb standard (najtańszy), w grze tylko przód | styl jak bohater, odwracanie się do rozmówcy | 2 |
| Slime | `assets/sprites/slime/south.png` | PixelLab, jeden kierunek | kierunki, animacja | 2 |
| King Slime | `assets/sprites/king_slime/south.png` | PixelLab, jeden kierunek | animacja, scenka ataku | 2 |

## Mapy i obiekty
| Co | Plik | Teraz | Czego brakuje | Priorytet |
|---|---|---|---|---|
| Kafelki map (trawa, ścieżki, drzewa, woda, skały) | `assets/tiles/Tileset*.png` | Ninja Adventure (CC0) | własne kafelki w jednej palecie | 1 |
| Wnętrza domu (ściany, podłogi, meble, łóżka, schody) | `assets/tiles/TilesetInterior*.png`, `TilesetElement.png`, `TilesetBed.png`, `TilesetWallSimple.png` | Ninja Adventure; ściany cienkie, schody małe | ściany z wysokością, większe schody, kuchnia i łazienka bardziej czytelne | 2 |
| Dom bohatera z zewnątrz | `assets/tiles/TilesetHouse.png` | Ninja Adventure | dom piętrowy pasujący do wnętrza | 2 |
| Stos drewna | `scenes/world/objects/woodpile.tscn` | Ninja Adventure | — | 3 |
| Pieniek z siekierą | `assets/objects/chopping_log.png`, `assets/items/axe.png` | sklejone z Ninja Adventure | jeden obrazek, siekiera lepiej wbita | 3 |
| Zwalona kłoda w lesie | `scenes/world/objects/fallen_log.tscn` | kafelek z TilesetNature (Ninja Adventure) | kłoda wyraźniejsza, animacja rąbania | 3 |
| Wejście do drzewa | `assets/objects/tree_exit.png` | PixelLab | do sprawdzenia w nowym stylu | 3 |

## Interfejs
| Co | Gdzie | Teraz | Czego brakuje | Priorytet |
|---|---|---|---|---|
| Okienka (dialog, walka, ekwipunek) | `scripts/ui/ui_style.gd` | prosty styl jak pierwsze Final Fantasy, domyślna czcionka | ramki, czcionka pixelowa, ikony przedmiotów w menu | 2 |

## Gotowe (nie trzeba)
- Kadry intro i logo TOWERIS (`assets/intro/`) – malowane, zatwierdzone.
