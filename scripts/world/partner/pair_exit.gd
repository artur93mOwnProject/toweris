class_name PairExit
extends MapExit
## Przejście dalej, przez które wychodzi się tylko we dwoje: zamknięte, dopóki towarzysz nie stoi obok bohatera.
## Bez tego dałoby się wyjść, zostawiając go na płycie, i ominąć zagadkę.

@export var alone_dialogue: Dialogue  ## co mówi bohater, gdy próbuje wyjść sam


func _ready() -> void:
	super()
	_listen.call_deferred()


func is_locked() -> bool:
	return super() or _is_alone()


func _listen() -> void:
	var hero := get_tree().get_first_node_in_group("hero") as Hero
	if hero:
		hero.bumped.connect(_on_hero_bumped)


func _is_alone() -> bool:
	var partner := Partner.for_map(get_parent())
	return partner != null and not partner.is_with_hero()


func _on_hero_bumped(target: Vector2i) -> void:
	if contains(target) and _is_alone() and not super.is_locked():
		(get_tree().get_first_node_in_group("hero") as Hero).release_keys()
		DialogueService.play(alone_dialogue)
