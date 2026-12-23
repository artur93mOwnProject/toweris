class_name DefeatPenalty
extends RefCounted
## Cena przegranej walki (bez sceny, do testów): część złota przepada, drużyna budzi się z pełnym HP i SP.

const GOLD_SHARE := 0.2  ## ta część złota przepada (w dół do całych monet)


static func gold_lost(gold: int) -> int:
	return floori(gold * GOLD_SHARE)


static func apply(party: Array[Battler], wallet: Wallet) -> void:
	wallet.spend(gold_lost(wallet.gold))
	for member in party:
		member.heal_full()
