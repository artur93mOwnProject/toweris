class_name LightField
extends RefCounted
## Światło na mapie sztolni: zwykła zapalona latarnia świeci dookoła (RootLight.reaches), a sygnałowa wysyła
## promień. Promień leci prosto nad podłogą i wodą, odbija się od bursztynowych luster i gaśnie na ścianie.
## Korzenie, których dotknie światło, cofają się.

const MAX_LENGTH := 400  ## bezpiecznik: lustra ustawione w pętlę

## Trasa każdego promienia: kratki od latarni do ściany (z zakrętami w lustrach).
var beams: Array[Array] = []

var _lamps: Array[Vector2i] = []
var _touched := {}  # kratki, przez które idzie jakiś promień


## `lamps`: kratki zapalonych zwykłych latarni; `sources`: kratka latarni sygnałowej -> kierunek promienia;
## `mirrors`: kratka lustra -> czy stoi jak „/” (inaczej „\”); `is_wall`: (kratka) -> bool.
func _init(lamps: Array[Vector2i], sources: Dictionary, mirrors: Dictionary, is_wall: Callable) -> void:
	_lamps = lamps
	for source: Vector2i in sources:
		beams.append(_trace(source, sources[source], mirrors, is_wall))


func opens(roots: Rect2i) -> bool:
	if RootLight.is_open(roots, _lamps):
		return true
	for y in range(roots.position.y, roots.end.y):
		for x in range(roots.position.x, roots.end.x):
			if _touched.has(Vector2i(x, y)):
				return true
	return false


## Odbicie: „/” zamienia prawo z górą, a „\” prawo z dołem.
static func reflect(direction: Vector2i, slash: bool) -> Vector2i:
	return Vector2i(-direction.y, -direction.x) if slash else Vector2i(direction.y, direction.x)


func _trace(source: Vector2i, direction: Vector2i, mirrors: Dictionary, is_wall: Callable) -> Array[Vector2i]:
	var path: Array[Vector2i] = [source]
	var at := source
	for i in MAX_LENGTH:
		at += direction
		if is_wall.call(at):
			break
		path.append(at)
		_touched[at] = true
		if mirrors.has(at):
			direction = reflect(direction, mirrors[at])
	return path
