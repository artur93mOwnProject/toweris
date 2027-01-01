class_name PlateGate
extends RootGate
## Młode korzenie, które słuchają płyt (RootPlate o tym samym `circuit`), a nie światła.
## Zapora dla dwojga (`needs_all`) po otwarciu ustawia `calm_flag` i zostaje otwarta.

const GROUP := "plate_gates"
const YOUNG: Array[Texture2D] = [
	preload("res://assets/objects/labyrinth/young_roots_1.png"), preload("res://assets/objects/labyrinth/young_roots_2.png"),
]

@export var circuit := ""
@export var needs_all := false


func _ready() -> void:
	super()
	add_to_group(GROUP)
	_listen.call_deferred()  # płyty mogą być na mapie dalej niż zapora


func _listen() -> void:
	for plate in _plates():
		plate.changed.connect(_on_plate_changed)


## Czy zapora stanęłaby na kratce `c`, gdyby `who` zszedł ze swojej płyty (a ktoś nie stał w samym przejściu).
func closes_without(who: Node2D, c: Vector2i) -> bool:
	return Grid.covers(cell, footprint, c) and not _is_calm() \
			and not PlateCircuit.is_open(_plate_cells(), RootPlate.standing(get_tree(), who), needs_all)


func _should_open() -> bool:
	return _is_calm() or PlateCircuit.is_open(_plate_cells(), RootPlate.standing(get_tree()), needs_all)


func _on_plate_changed() -> void:
	if needs_all and _should_open() and not _is_calm():
		Sound.play(&"power_up")
		Game.set_flag(calm_flag)  # odświeży zaporę
	else:
		_refresh()


func _shows_opening() -> bool:
	return needs_all or super()


func _plates() -> Array[RootPlate]:
	var found: Array[RootPlate] = []
	for plate: RootPlate in get_tree().get_nodes_in_group(RootPlate.GROUP):
		if plate.circuit == circuit and plate.get_parent() == get_parent():
			found.append(plate)
	return found


func _plate_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for plate in _plates():
		cells.append(plate.cell)
	return cells


func _clump_textures() -> Array[Texture2D]:
	return YOUNG
