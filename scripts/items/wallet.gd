class_name Wallet
extends RefCounted
## Portfel drużyny: złoto wspólne dla wszystkich (w Game.wallet).

signal changed

var gold := 0


## Dokłada złoto; kwoty zerowe i ujemne pomija (wydawanie dojdzie ze sklepem).
func add(amount: int) -> void:
	if amount <= 0:
		return
	gold += amount
	changed.emit()
