class_name Npc
extends MapObject
## Postać na mapie (mama, mieszkańcy): stoi na swojej kratce, blokuje ruch i rozmawia,
## gdy bohater stanie obok, patrzy na nią i naciśnie klawisz akcji (Enter). Co mówi, zależy od flag
## fabularnych (`talk`); samą rozmowę prowadzi mapa (FloorMap).

@export var talk: NpcTalk


func _ready() -> void:
	super()
	add_to_group("npcs")
