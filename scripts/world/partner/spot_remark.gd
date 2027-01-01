class_name SpotRemark
extends Node
## Krótka uwaga (jeden raz w grze), gdy bohater wejdzie na kratki `area`, np. pomysł Asebiego przed szczeliną.

@export var area := Rect2i()  ## kratki mapy
@export var needs_flag := ""  ## dopiero od tej flagi (np. towarzysz czeka na płycie)
@export var skip_flag := ""  ## bez uwagi, gdy gracz już to zrobił
@export var once_flag := ""
@export var dialogue: Dialogue


func _ready() -> void:
	assert(not once_flag.is_empty(), "Uwaga bez flagi powtarzałaby się co krok")
	_listen.call_deferred()


func _listen() -> void:
	var hero := get_tree().get_first_node_in_group("hero") as Hero
	if hero:
		hero.stepped.connect(_on_hero_stepped.bind(hero))


func _on_hero_stepped(cell: Vector2i, hero: Hero) -> void:
	if not area.has_point(cell) or DialogueService.is_playing or Game.changing_map:
		return
	if not FlagGate.new(needs_flag, once_flag).is_open(Game.has_flag) or Game.has_flag(skip_flag):
		return
	Game.set_flag(once_flag)
	hero.release_keys()
	DialogueService.play(dialogue)
