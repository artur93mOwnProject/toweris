class_name Interactable
extends MapObject
## Postać albo obiekt na mapie, z którym bohater wchodzi w interakcję (mama, mieszkańcy, pieniek
## z siekierą): stoi na swojej kratce, blokuje ruch i reaguje, gdy bohater stanie obok, patrzy na nią
## i naciśnie klawisz akcji (Enter). Co się dzieje, zależy od flag fabularnych (`talk`);
## samą rozmowę prowadzi mapa (FloorMap).

@export var talk: Talk


func _ready() -> void:
	super()
	add_to_group("interactables")
