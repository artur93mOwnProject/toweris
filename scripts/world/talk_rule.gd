class_name TalkRule
extends Resource
## Jedna możliwa rozmowa z postacią albo obiektem: dialog pokazywany, gdy stan gry pasuje do warunków
## (flagi fabularne, założony przedmiot). Po rozmowie może ustawić flagę (np. „zadanie przyjęte”),
## dać przedmiot do plecaka (np. siekierę z pieńka), zabrać przedmioty (drewno dla mamy),
## „zakończyć” obiekt (np. porąbany kloc znika), zamknąć rozdział planszą (koniec prologu)
## i otworzyć sklep albo naukę u nauczyciela (`trader`).

## Znacznik nad postacią, gdy to jej następna rozmowa: QUEST „!” (ma zadanie), TURN_IN „?” (czeka na zwrot),
## PICKUP błysk (jest tu coś do wzięcia).
enum Marker { NONE, QUEST, TURN_IN, PICKUP }

@export var requires_flags: Array[String] = []  ## wszystkie muszą być ustawione
@export var missing_flags: Array[String] = []  ## żadna nie może być ustawiona
@export var requires_equipped: Item  ## musi być założony (np. siekiera do rąbania); puste = bez warunku
@export var dialogue: Dialogue
@export var marker := Marker.NONE
@export var side := false  ## zadanie poboczne: znacznik widać na miejscu, ale mapa nie prowadzi do niego z innych map
@export var step := false  ## krok w trakcie zadania (np. świadek): „?” zachęca do rozmowy, ale nic się jeszcze nie kończy
@export var news := false  ## ma coś nowego do powiedzenia, choć to nie zadanie: trzy kropki nad głową, bez celu na mapie
@export var sets_flag := ""  ## ustawiana po rozmowie; pusta = nic
@export var gives_item: Item  ## trafia do plecaka po rozmowie; puste = nic
@export var takes_item: Item  ## zabierany z plecaka po rozmowie (np. drewno oddane mamie); puste = nic
@export var takes_amount := 1
@export var gives_gold := 0  ## nagroda w złocie po rozmowie (np. za dostarczoną paczkę)
@export var marks_done := false  ## po rozmowie ustawia `done_flag` obiektu (Interactable), który wtedy znika
@export var rests := false  ## odpoczynek przy ognisku: pełne HP i SP drużyny oraz autozapis
@export var trader: Trader  ## po rozmowie otwiera okno sklepu albo nauki; puste = nic
## Pojedynek zaraz po rozmowie: postać staje do walki jako ten potwór, a potem wraca na swoje miejsce.
## Wygraną zapamiętuje Monster.defeat_flag; ucieczka i przegrana niczego nie zmieniają.
@export var duel: PackedScene
@export var after_duel: Dialogue  ## kwestia po pojedynku; bez `duel_lost` niezależna od wyniku
@export var duel_lost: Dialogue  ## kwestia po przegranym pojedynku (próba do powtórzenia)
@export var passes_night := false  ## ekran gaśnie i jest rano: `sets_flag` ustawia się dopiero w ciemności (Game.pass_night)
@export var chapter_end := ""  ## klucz tytułu planszy końca rozdziału (np. CHAPTER_END_PROLOGUE); pusty = nic


## Czy rozmowa pasuje do stanu gry.
func applies(context: TalkContext) -> bool:
	for flag in requires_flags:
		if not context.has_flag(flag):
			return false
	for flag in missing_flags:
		if context.has_flag(flag):
			return false
	return requires_equipped == null or context.is_equipped(requires_equipped)


## Kwestia po pojedynku (null = cisza).
func words_after_duel(won: bool) -> Dialogue:
	return duel_lost if duel_lost and not won else after_duel


## Czy ta rozmowa kończy zadanie albo rozdział (wtedy gra robi autozapis).
func ends_mission() -> bool:
	return (marker == Marker.TURN_IN and not step) or rests or not chapter_end.is_empty()


## Efekt dźwiękowy skutków rozmowy; pusty = cisza.
func sound() -> StringName:
	if not step and (marker == Marker.QUEST or marker == Marker.TURN_IN):
		return &"quest"
	if rests:
		return &"sleep"
	if gives_item:
		return &"item"
	return &"coin" if gives_gold > 0 else &""


## Skutki rozmowy dla plecaka, sakiewki i flag (bez obiektu i planszy, które obsługuje mapa).
## `set_flag`: funkcja (flag: String) -> void, w grze Game.set_flag.
func apply(inventory: Inventory, wallet: Wallet, set_flag: Callable) -> void:
	if gives_gold > 0:
		wallet.add(gives_gold)
	if gives_item:
		inventory.add(gives_item)
	if takes_item:
		for i in takes_amount:
			inventory.remove(takes_item)
	if not sets_flag.is_empty() and not passes_night:
		set_flag.call(sets_flag)
