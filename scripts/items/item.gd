class_name Item
extends Resource
## Przedmiot (dane w data/items/*.tres): nazwa i opis jako klucze tłumaczeń, miejsce na ciele
## (broń, …) i premie do statystyk po założeniu.

enum Slot { NONE, WEAPON }  ## NONE = nie da się założyć (np. mikstura)
enum WeaponKind { NONE, BLADE }  ## rodzaj broni dla umiejętności; BLADE = sieczna (siekiera, miecz)

@export var display_name := ""  ## klucz tłumaczenia, np. ITEM_AXE
@export var description := ""  ## klucz tłumaczenia opisu
@export var icon: Texture2D
@export var slot := Slot.NONE
@export var attack_bonus := 0  ## dodawane do ataku (min i max), gdy przedmiot jest założony
@export var weapon_kind := WeaponKind.NONE


func is_equippable() -> bool:
	return slot != Slot.NONE
