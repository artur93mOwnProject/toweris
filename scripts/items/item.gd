class_name Item
extends Resource
## Przedmiot (dane w data/items/*.tres): nazwa i opis jako klucze tłumaczeń, miejsce na ciele
## (broń, hełm, ...) i premie do statystyk po założeniu, albo działanie po użyciu (mikstura; reguły: ItemUse).

## Miejsce na ciele; NONE = nie da się założyć (np. mikstura). Nowe miejsca tylko na końcu,
## bo pliki .tres zapisują numer (siekiera ma slot = 1).
enum Slot { NONE, WEAPON, SHIELD, HELMET, ARMOR, BOOTS, BADGE }  ## BADGE = przypinka na szalu (Liść Hanataki, ...)
## Rodzaj broni (umiejętności, BattlerStats.weapon_kinds); BLADE = sieczna (siekiera, miecz), NEEDLES = igły do rzucania.
## Nowe rodzaje tylko na końcu.
enum WeaponKind { NONE, BLADE, NEEDLES }

@export var display_name := ""  ## klucz tłumaczenia, np. ITEM_AXE
@export var description := ""  ## klucz tłumaczenia opisu
@export var icon: Texture2D
## Warstwa na dużej postaci w zakładce Ekwipunek (przodem, płótno jak klatka bohatera 48×48,
## przezroczyste tło); null = rzeczy nie widać na postaci. Na mapie i w walce nieużywana.
@export var worn_texture: Texture2D
## Ciosy bohatera z tą bronią w ręku (animacje attack_* i heavy_*); null = bije jak bez broni.
@export var battle_frames: SpriteFrames
@export var slot := Slot.NONE
@export var attack_bonus := 0  ## dodawane do ataku (min i max), gdy przedmiot jest założony
@export var defense_bonus := 0  ## premie do pozostałych statystyk, gdy przedmiot jest założony
@export var magic_defense_bonus := 0
@export var power_bonus := 0
@export var speed_bonus := 0
@export var luck_bonus := 0
@export var weapon_kind := WeaponKind.NONE
@export var projectile: BattleClip  ## broń do rzucania: zwykły atak leci do celu bez doskoku; null = cios z bliska
@export var heal_amount := 0  ## tyle HP przywraca użycie (w walce); 0 = nie leczy
## Pamiątka: nie zajmuje miejsca na ciele, a jej premie działają, dopóki leży w plecaku (Keepsakes).
@export var keepsake := false
## Obrażenia rzuconego przedmiotu (kamień): od throw_min do throw_max; throw_max 0 = nie da się rzucić.
@export var throw_min := 0
@export var throw_max := 0


func is_equippable() -> bool:
	return slot != Slot.NONE


## Czy przedmiot da się zużyć (komenda Przedmioty w walce).
func is_usable() -> bool:
	return heal_amount > 0 or is_throwable()


## Czy przedmiotem rzuca się w potwora (wtedy w walce wybiera się cel).
func is_throwable() -> bool:
	return throw_max > 0


## Jedna linia o tym, co przedmiot daje (plecak, lista w walce, sklep); "" = nic z liczb.
func effect_text() -> String:
	if heal_amount > 0:
		return tr("ITEM_HEALS") % heal_amount
	if is_throwable():
		return tr("ITEM_THROWS") % [throw_min, throw_max]
	if attack_bonus > 0:
		return tr("BAG_ATTACK_BONUS") % attack_bonus
	return ""
