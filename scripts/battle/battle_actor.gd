class_name BattleActor
extends RefCounted
## Postać walcząca na mapie: węzeł na mapie (bohater albo potwór, stopy na jego pozycji) i jego grafika
## (dziecko `Sprite`, wyśrodkowane z przesunięciem w górę). Podaje punkty do efektów w układzie mapy.

const HEAD_SIZE := 16  ## miniatura głowy w kolejce tur (piksele)
const IDLE := &"idle"  ## animacja stania potwora

var node: Node2D
var visual: Node2D  ## Sprite2D albo AnimatedSprite2D

var _sole := 0  # ile pikseli pod pozycją węzła są stopy na grafice
var _head: Texture2D  # miniatura z początku walki, żeby kolejka nie pokazywała głowy w trakcie ruchu


func _init(map_node: Node2D) -> void:
	node = map_node
	visual = map_node.get_node("Sprite")


func texture() -> Texture2D:
	if visual is AnimatedSprite2D:
		var animated := visual as AnimatedSprite2D
		return animated.sprite_frames.get_frame_texture(animated.animation, animated.frame)
	return (visual as Sprite2D).texture


func feet() -> Vector2:
	return node.global_position


## Środek grafiki (tam rysujemy cięcie i iskrę).
func center() -> Vector2:
	return visual.global_position + _offset()


## Miejsce, gdzie postać dotyka ziemi (tam zaczepiamy efekty). Potwór może akurat podskakiwać,
## więc liczy się najniższa klatka jego stania, a nie ta na ekranie.
func ground() -> Vector2:
	if _sole == 0:
		for tex in _standing_textures():
			var bottom := tex.get_image().get_used_rect().end.y - tex.get_height() / 2.0
			_sole = maxi(_sole, roundi(center().y - feet().y + bottom))
	return feet() + Vector2(0, _sole)


func _standing_textures() -> Array[Texture2D]:
	var result: Array[Texture2D] = []
	if visual is AnimatedSprite2D:
		var frames := (visual as AnimatedSprite2D).sprite_frames
		if frames.has_animation(IDLE):
			for i in frames.get_frame_count(IDLE):
				result.append(frames.get_frame_texture(IDLE, i))
	if result.is_empty():
		result.append(texture())
	return result


## Czubek grafiki (nad nim znacznik potwora z ikoną zamiaru).
func top() -> Vector2:
	return center() - Vector2(0, texture().get_height() / 2.0)


## Ile kratek szerokości zajmuje na mapie (duży potwór więcej niż jedną).
func width_cells() -> int:
	return (node as Monster).footprint.x if node is Monster else 1


## Miniatura do kolejki tur: górne HEAD_SIZE pikseli widocznej części grafiki.
func head() -> Texture2D:
	if _head:
		return _head
	var tex := (node as Fighter).unarmed_texture() if node is Fighter else texture()
	var used := tex.get_image().get_used_rect()
	var width := mini(HEAD_SIZE, used.size.x)
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(used.get_center().x - width / 2, used.position.y, width, mini(HEAD_SIZE, used.size.y))
	_head = atlas
	return atlas


func _offset() -> Vector2:
	return (visual as Sprite2D).offset if visual is Sprite2D else (visual as AnimatedSprite2D).offset
