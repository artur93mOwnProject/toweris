class_name Offer
extends RefCounted
## Jedna pozycja w oknie sklepu albo nauki (TradeMenu): coś do kupienia za złoto. Zasady bez węzłów:
## najpierw sprawdzamy wszystkie powody odmowy, dopiero potem pobieramy złoto i wydajemy towar.
## Rodzaje: ItemOffer (przedmiot), LessonOffer (umiejętność), RespecOffer (cofnięcie punktów).

## Zakładka w oknie sklepu (Shelves); ALL = oferta bez własnej półki (nauka, nocleg).
enum Shelf { ALL, WEAPONS, WEAR, SUPPLIES }

const NO_GOLD := "TRADE_NO_GOLD"

var price := 0


func _init(cost: int) -> void:
	price = cost


## Dlaczego nie da się teraz kupić (klucz tłumaczenia); "" = da się.
func refusal(wallet: Wallet) -> String:
	var blocked := _blocked()
	if not blocked.is_empty():
		return blocked
	return "" if wallet.can_afford(price) else NO_GOLD


## Kupuje; false (i nic się nie zmienia), gdy jest powód odmowy.
func buy(wallet: Wallet) -> bool:
	if not refusal(wallet).is_empty() or not wallet.spend(price):
		return false
	_deliver()
	return true


## Napis w kolumnie ceny: cena albo, gdy kupić się nie da z innego powodu niż złoto, krótki stan.
func tag() -> String:
	var blocked := _blocked()
	return tr("TRADE_PRICE") % price if blocked.is_empty() else tr(blocked + "_TAG")


func title() -> String:
	return ""


## Opis pod listą.
func info() -> String:
	return ""


func icon() -> Texture2D:
	return null


func shelf() -> Shelf:
	return Shelf.ALL


## Kolor wstążki na karcie i drobny napis pod nazwą.
func tint() -> Color:
	return UiStyle.COLOR_BORDER


func subtitle() -> String:
	return tr("TRADE_PRICE") % price


## Umiejętność, którą ten zakup daje: okno pokaże wtedy scenę nauki (SkillReveal). null = zwykły zakup.
func teaches() -> Skill:
	return null


## Komunikat po udanym zakupie.
func done_text() -> String:
	return ""


## Efekt dźwiękowy udanego zakupu.
func sound() -> StringName:
	return &"coin"


## Powód odmowy niezależny od złota; "" = brak. Do klucza `<powód>_TAG` sięga tag().
func _blocked() -> String:
	return ""


## Wydaje to, za co zapłacono.
func _deliver() -> void:
	pass
