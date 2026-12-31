class_name LeafTurn
extends Resource
## Jedna para kandydatów w trzeciej części egzaminu (LeafTrial): kto podchodzi do urzędnika, kto dostaje Liść do ręki,
## komu zostaje i co przy tym mówią.

@export var people: Array[String] = []  ## nazwy węzłów na mapie: od lewej, dwie osoby
@export var call: Dialogue  ## urzędnik woła parę; puste = para już wie, że jej kolej
@export var talk: Dialogue  ## z Liściem w ręku
@export var passes: Array[int] = []  ## kolejne osoby (indeksy `people`), przez których ręce idzie Liść
@export var parting: Dialogue  ## pożegnanie, gdy wszyscy zdali
