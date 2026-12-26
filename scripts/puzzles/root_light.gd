class_name RootLight
extends RefCounted
## Zasady zagadki z latarniami i żywymi korzeniami: bohater ma dwie iskry swojego ognia. Zapalona latarnia
## zatrzymuje iskrę, a zgaszona ją oddaje. Korzenie cofają się, dopóki choć jedna zapalona latarnia sięga
## do nich światłem. Każdy ruch da się od razu cofnąć, więc nie można utknąć.

const SPARKS := 2
const REACH := 9.0  ## kratki od latarni do środka korzeni


## Ile iskier bohater ma przy sobie, gdy `lit` latarni się pali.
static func sparks_left(lit: int) -> int:
	return maxi(SPARKS - lit, 0)


## Zapaloną można zawsze zgasić, zgaszoną zapalić tylko iskrą.
static func can_toggle(is_lit: bool, lit: int) -> bool:
	return is_lit or sparks_left(lit) > 0


## Środek korzeni zajmujących kratki `area`.
static func center_of(area: Rect2i) -> Vector2:
	return Vector2(area.position) + Vector2(area.size - Vector2i.ONE) / 2.0


static func reaches(lamp: Vector2i, roots: Rect2i) -> bool:
	return Vector2(lamp).distance_to(center_of(roots)) <= REACH


## Czy któraś z zapalonych latarni (`lit`: ich kratki) odsuwa korzenie.
static func is_open(roots: Rect2i, lit: Array[Vector2i]) -> bool:
	return lit.any(func(lamp: Vector2i) -> bool: return reaches(lamp, roots))
