class_name Shelves
extends RefCounted
## Półki sklepu bez sceny (do testów): dzieli oferty na zakładki okna (broń, ubiór, zapasy). Zakładki są tylko
## wtedy, gdy towary leżą na co najmniej dwóch półkach; pierwsza pokazuje wszystko.

const TITLES := {
	Offer.Shelf.ALL: "SHELF_ALL",
	Offer.Shelf.WEAPONS: "SHELF_WEAPONS",
	Offer.Shelf.WEAR: "SHELF_WEAR",
	Offer.Shelf.SUPPLIES: "SHELF_SUPPLIES",
}
const COLORS := {
	Offer.Shelf.ALL: Color("c98a1a"),
	Offer.Shelf.WEAPONS: Color("b8361e"),
	Offer.Shelf.WEAR: Color("7a4a2a"),
	Offer.Shelf.SUPPLIES: Color("2f7a4a"),
}


## Zakładki dla `offers` w stałej kolejności; pusta tablica = okno bez zakładek.
static func tabs(offers: Array[Offer]) -> Array[Offer.Shelf]:
	var result: Array[Offer.Shelf] = [Offer.Shelf.ALL]
	for shelf: Offer.Shelf in TITLES:
		if shelf != Offer.Shelf.ALL and offers.any(func(offer: Offer) -> bool: return offer.shelf() == shelf):
			result.append(shelf)
	if result.size() <= 2:  # jedna półka: bez zakładek
		result.clear()
	return result


## Oferty z półki `shelf` w kolejności sprzedawcy.
static func on(offers: Array[Offer], shelf: Offer.Shelf) -> Array[Offer]:
	return offers.filter(func(offer: Offer) -> bool: return shelf == Offer.Shelf.ALL or offer.shelf() == shelf)
