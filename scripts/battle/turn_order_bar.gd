class_name TurnOrderBar
extends Control
## Kolejka tur u góry ekranu walki (wyśrodkowana): miniatury głów w kolejności ruchów (TurnOrder), ten, kto teraz
## działa, w żółtej ramce.

const SLOT := 18  ## miniatura 16 px + ramka
const GAP := 2
const COLOR_FRAME := Color("101830")
const COLOR_BACK := Color("1d2f8a")

var _slots: Array[Control] = []


## `heads`: Battler -> Texture2D (BattleActor.head).
func show_round(order: Array[Battler], heads: Dictionary, current: Battler) -> void:
	for slot in _slots:
		slot.queue_free()
	_slots.clear()
	for i in order.size():
		var b := order[i]
		var frame := ColorRect.new()
		frame.color = UiStyle.COLOR_HIGHLIGHT if b == current else COLOR_FRAME
		frame.position = Vector2(i * (SLOT + GAP), 0)
		frame.size = Vector2(SLOT, SLOT)
		add_child(frame)
		var back := ColorRect.new()
		back.color = COLOR_BACK
		back.position = Vector2.ONE
		back.size = Vector2(SLOT - 2, SLOT - 2)
		frame.add_child(back)
		var head := TextureRect.new()
		head.texture = heads[b]
		head.position = Vector2.ONE
		head.size = Vector2(SLOT - 2, SLOT - 2)
		head.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		frame.add_child(head)
		_slots.append(frame)
	var width := order.size() * (SLOT + GAP) - GAP
	position.x = roundf((get_viewport_rect().size.x - width) / 2.0)
