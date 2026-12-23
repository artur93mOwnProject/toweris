class_name EncounterEntry
extends Resource
## Jeden rodzaj grupy w tabeli spotkań: jaki potwór, jak często i po ilu.

@export var monster: PackedScene  ## scena z Monster (scenes/monsters/)
@export var weight := 1  ## im więcej, tym częściej (względem innych wpisów)
@export var min_count := 1
@export var max_count := 1
