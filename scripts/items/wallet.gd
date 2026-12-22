class_name Wallet
extends RefCounted
## Portfel drużyny: złoto wspólne dla wszystkich (w Game.wallet).

signal changed

var gold := 0


## Dokłada złoto; kwoty zerowe i ujemne pomija.
func add(amount: int) -> void:
	if amount <= 0:
		return
	gold += amount
	changed.emit()


func can_afford(amount: int) -> bool:
	return amount >= 0 and gold >= amount


## Płaci `amount`; false (i nic się nie zmienia), gdy złota jest za mało.
func spend(amount: int) -> bool:
	if not can_afford(amount):
		return false
	gold -= amount
	changed.emit()
	return true
