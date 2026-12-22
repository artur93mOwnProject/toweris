class_name Item
extends Resource
## Przedmiot (dane w data/items/*.tres): nazwa i opis jako klucze tłumaczeń, miejsce na ciele
## (broń, hełm, ...) i premie do statystyk po założeniu, albo działanie po użyciu (mikstura; reguły: ItemUse).

## Miejsce na ciele; NONE = nie da się założyć (np. mikstura). Nowe miejsca tylko na końcu,
## bo pliki .tres zapisują numer (siekiera ma slot = 1).
enum Slot { NONE, WEAPON, SHIELD, HELMET, ARMOR, BOOTS, BADGE }  ## BADGE = przypinka na szalu (Liść Hanataki, ...)
enum WeaponKind { NONE, BLADE }  ## rodzaj broni dla umiejętności; BLADE = sieczna (siekiera, miecz)

@export var display_name := ""  ## klucz tłumaczenia, np. ITEM_AXE
@export var description := ""  ## klucz tłumaczenia opisu
@export var icon: Texture2D
## Warstwa na dużej postaci w zakładce Ekwipunek (przodem, płótno jak klatka bohatera 48×48,
## przezroczyste tło); null = rzeczy nie widać na postaci. Na mapie i w walce nieużywana.
@export var worn_texture: Texture2D
@export var slot := Slot.NONE
@export var attack_bonus := 0  ## dodawane do ataku (min i max), gdy przedmiot jest założony
@export var defense_bonus := 0  ## premie do pozostałych statystyk, gdy przedmiot jest założony
@export var magic_defense_bonus := 0
@export var power_bonus := 0
@export var speed_bonus := 0
@export var luck_bonus := 0
@export var weapon_kind := WeaponKind.NONE
@export var heal_amount := 0  ## tyle HP przywraca użycie (w walce); 0 = nie leczy


func is_equippable() -> bool:
	return slot != Slot.NONE


## Czy przedmiot da się zużyć (komenda Przedmioty w walce).
func is_usable() -> bool:
	return heal_amount > 0
