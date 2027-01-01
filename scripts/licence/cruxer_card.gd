class_name CruxerCard
extends Control
## Karta Cruxera: przód (CardFront) i album potworów (MonsterAlbum) obok siebie. Ta sama w menu (zakładka Bohater)
## i w scenie wręczenia (CardScreen). Strzałki chodzą po albumie.

const FRONT := Rect2(8, 4, 228, 206)
const ALBUM := Rect2(242, 4, 214, 206)

var _album: MonsterAlbum


func _init(member: Battler, bestiary: Bestiary, has_flag: Callable) -> void:
	add_child(CardFront.new(FRONT, member, CruxerRecord.remark(has_flag)))
	_album = MonsterAlbum.new(ALBUM, bestiary)
	add_child(_album)


## Strzałki i pad; false = klawisz nie dla Karty albo nie ma dokąd iść.
func handle(event: InputEvent) -> bool:
	return _album.move(step_from(event))


static func step_from(event: InputEvent) -> Vector2i:
	for direction: Array in [["move_left", "ui_left", Vector2i.LEFT], ["move_right", "ui_right", Vector2i.RIGHT],
			["move_up", "ui_up", Vector2i.UP], ["move_down", "ui_down", Vector2i.DOWN]]:
		if event.is_action_pressed(direction[0]) or event.is_action_pressed(direction[1]):
			return direction[2]
	return Vector2i.ZERO
