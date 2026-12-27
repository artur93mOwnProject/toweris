class_name WanderRule
extends RefCounted
## Dokąd potwór odchodzi, krążąc po mapie, bez sceny (do testów): trzyma się środka jaskini albo polany.
## Miejsce ocenia liczba wolnych kratek dookoła (`openness`), więc potwór nie idzie tam, gdzie jest ciaśniej
## niż na jego kratce, a z ciasnego kąta wychodzi. W wąskim przejściu dalej chodzi tam i z powrotem.

const AROUND: Array[Vector2i] = [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(1, 0),
	Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
	Vector2i(0, -2),  # sprite jest wyższy od kratki, więc pod ścianą zasłaniałby ją głową
]


## Ile kratek dookoła `cell` jest wolnych; `is_free` to funkcja (Vector2i) -> bool.
static func openness(cell: Vector2i, is_free: Callable) -> int:
	return AROUND.filter(func(offset: Vector2i) -> bool: return is_free.call(cell + offset)).size()


static func may_step(from: Vector2i, to: Vector2i, is_free: Callable) -> bool:
	return is_free.call(to) and openness(to, is_free) >= openness(from, is_free)
