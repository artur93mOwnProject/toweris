class_name BellTurn
extends Resource
## Jedno uderzenie w dzwon podczas próby kandydatów (BellTrial): kto podchodzi, ile punktów pokaże licznik
## i dokąd idzie potem.

enum Leaves { STAYS, TO_ARENA, HOME }  ## wraca na swoje miejsce, wychodzi na plac egzaminu albo odpada i wychodzi na miasto

@export var person := ""  ## nazwa węzła postaci na mapie
@export var name_key := ""  ## imię na liczniku
@export var score := 0
@export var sound := ""
@export var before: Dialogue  ## zanim ruszy do dzwonu
@export var after: Dialogue  ## gdy licznik się zatrzyma
@export var leaves := Leaves.STAYS
@export var leaves_at_once := false  ## odchodzi, nie czekając na komentarz `after`
