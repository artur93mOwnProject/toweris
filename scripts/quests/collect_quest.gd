class_name CollectQuest
extends Resource
## Zadanie „zbierz N sztuk przedmiotu” (np. 3 drewna dla mamy; dane w data/quests/*.tres).
## Trwa od flagi `active_flag` (zadanie przyjęte) do `done_flag` (zebrane); postęp to liczba
## sztuk w plecaku. Licznik na ekranie i zakończenie obsługują Game i QuestHud.

@export var item: Item
@export var amount := 3
@export var active_flag := ""  ## ustawiona = zadanie przyjęte
@export var done_flag := ""  ## ustawiana, gdy w plecaku jest dość sztuk
@export var counter_text := ""  ## klucz tłumaczenia licznika, np. „Firewood %d/%d”
@export var done_dialogue: Dialogue  ## kwestia po zebraniu (np. „Wystarczy, wracam do domu”)


## Czy licznik ma być widoczny: zadanie przyjęte i jeszcze nie zebrane.
func is_active(has_flag: Callable) -> bool:
	return has_flag.call(active_flag) and not has_flag.call(done_flag)


## Ile sztuk już zebrano (najwyżej `amount`).
func progress(inventory: Inventory) -> int:
	return mini(inventory.count(item), amount)


func is_complete(inventory: Inventory) -> bool:
	return inventory.count(item) >= amount
