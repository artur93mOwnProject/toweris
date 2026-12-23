class_name EncounterTable
extends Resource
## Losowe walki jednego obszaru (data/encounters/): jak często i z kim.

@export var safe_steps := 8  ## bezpieczne kroki po wejściu na mapę i po walce
@export_range(0.0, 1.0) var chance := 0.06  ## szansa na walkę przy każdym kolejnym kroku
@export var entries: Array[EncounterEntry] = []


## Losuje grupę potworów (sceny, po jednej na każdego) wg wag wpisów; pusta tabela = pusta grupa.
func pick_group(rng: RandomNumberGenerator) -> Array[PackedScene]:
	var group: Array[PackedScene] = []
	var entry := entry_at(rng.randi_range(0, maxi(total_weight() - 1, 0)))
	if entry:
		for i in rng.randi_range(entry.min_count, entry.max_count):
			group.append(entry.monster)
		group.append_array(entry.companions)
	return group


func total_weight() -> int:
	var total := 0
	for entry in entries:
		total += entry.weight
	return total


## Wpis, na który pada punkt `point` z [0, total_weight()).
func entry_at(point: int) -> EncounterEntry:
	for entry in entries:
		point -= entry.weight
		if point < 0:
			return entry
	return null
