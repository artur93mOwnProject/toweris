class_name FloorMap
extends Node2D
## Piętro Studni: łączy bohatera z potworami i obsługuje spotkania.
## Na razie spotkanie = napis „Walka!” i potwór znika (prawdziwa walka w kroku 4).

signal battle_started(monster: Monster)
signal battle_finished(monster: Monster)

const PLACEHOLDER_BATTLE_TIME := 1.5  # s; tymczasowo, zanim powstanie ekran walki

var in_battle := false

var _banner: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # działa też, gdy świat jest zapauzowany
	for child in get_children():
		if child is Hero or child is Monster:
			child.process_mode = Node.PROCESS_MODE_PAUSABLE
		if child is Hero:
			child.encountered.connect(_on_encounter)
		elif child is Monster:
			child.encountered.connect(_on_encounter)
	_banner = _make_banner()


func _on_encounter(monster: Monster) -> void:
	if in_battle:
		return
	in_battle = true
	get_tree().paused = true
	_banner.text = "Walka! %s" % monster.display_name
	_banner.show()
	battle_started.emit(monster)
	await get_tree().create_timer(PLACEHOLDER_BATTLE_TIME).timeout
	_banner.hide()
	monster.queue_free()  # tymczasowo: bohater zawsze wygrywa
	get_tree().paused = false
	in_battle = false
	battle_finished.emit(monster)


func _make_banner() -> Label:
	var layer := CanvasLayer.new()
	add_child(layer)
	var label := Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	label.grow_vertical = Control.GROW_DIRECTION_BOTH
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.2))
	label.add_theme_constant_override("outline_size", 6)
	label.hide()
	layer.add_child(label)
	return label
