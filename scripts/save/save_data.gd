class_name SaveData
extends RefCounted
## Jeden zapis gry w pamięci: cały stan, który ma przetrwać wyjście z gry, i miejsce bohatera na mapie.
## Na tekst zamienia go SaveCodec, a Game bierze z niego stan (Game.resume).

var saved_at := 0.0  ## czas zapisu (sekundy uniksowe): po nim poznajemy nowszy zapis
var map := ""  ## ścieżka sceny mapy
var cell := Vector2i.ZERO
var facing := Vector2i.DOWN
var party: Array[Battler] = []
var inventory := Inventory.new()
var wallet := Wallet.new()
var bestiary := Bestiary.new()
var flags := {}
var world_visits: Array[Vector2i] = []
