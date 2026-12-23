extends TestCase

const DIR := "user://saves_unit_test"

var _store: SaveStore


func before_each() -> void:
	_clean()
	_store = SaveStore.new(DIR)


func after_each() -> void:
	_clean()


func _clean() -> void:
	for file in DirAccess.get_files_at(DIR) if DirAccess.dir_exists_absolute(DIR) else PackedStringArray():
		DirAccess.remove_absolute(DIR.path_join(file))
	DirAccess.remove_absolute(DIR)


func _sample(gold: int, saved_at: float) -> SaveData:
	var data := SaveSamples.full()
	data.wallet.gold = gold
	data.saved_at = saved_at
	return data


func _spoil(slot: SaveStore.Slot, text: String) -> void:
	var file := FileAccess.open(_store.path_of(slot), FileAccess.WRITE)
	file.store_string(text)
	file.close()


func test_missing_files_mean_no_save_and_no_problem() -> void:
	assert_eq(_store.latest(), null)
	assert_false(_store.has_problem())


func test_written_game_can_be_read() -> void:
	assert_true(_store.write(SaveStore.Slot.MANUAL, _sample(5, 1.0)))
	assert_eq(_store.latest().wallet.gold, 5)
	assert_eq(DirAccess.get_files_at(DIR), PackedStringArray(["manual.json"]), "bez pliku tymczasowego")


func test_latest_is_the_newer_of_both() -> void:
	_store.write(SaveStore.Slot.MANUAL, _sample(5, 20.0))
	_store.write(SaveStore.Slot.AUTO, _sample(9, 10.0))
	assert_eq(_store.latest().wallet.gold, 5)
	_store.write(SaveStore.Slot.AUTO, _sample(11, 30.0))
	assert_eq(_store.latest().wallet.gold, 11)


func test_damaged_file_is_replaced_by_its_copy() -> void:
	_store.write(SaveStore.Slot.MANUAL, _sample(5, 1.0))
	_store.write(SaveStore.Slot.MANUAL, _sample(6, 2.0))
	for text: String in ["", "{\"version\": 1", "[1, 2]", "{}", "\\x7f<>"]:
		_spoil(SaveStore.Slot.MANUAL, text)
		assert_eq(_store.latest().wallet.gold, 5, "kopia poprzedniego zapisu")
		assert_true(_store.has_problem())


func test_damaged_file_without_copy_is_no_save() -> void:
	_store.write(SaveStore.Slot.AUTO, _sample(5, 1.0))
	_spoil(SaveStore.Slot.AUTO, "{\"version\": 1}")
	assert_eq(_store.latest(), null)
	assert_true(_store.has_problem())


func test_saving_over_a_damaged_file_keeps_it_and_the_copy() -> void:
	_store.write(SaveStore.Slot.MANUAL, _sample(5, 1.0))
	_store.write(SaveStore.Slot.MANUAL, _sample(6, 2.0))
	_spoil(SaveStore.Slot.MANUAL, "broken")
	assert_true(_store.write(SaveStore.Slot.MANUAL, _sample(7, 3.0)))
	assert_eq(_store.latest().wallet.gold, 7)
	assert_true(FileAccess.file_exists(_store.path_of(SaveStore.Slot.MANUAL) + ".damaged"))
	assert_true(FileAccess.file_exists(_store.path_of(SaveStore.Slot.MANUAL) + SaveStore.BACKUP))


func test_newer_save_is_not_loaded_nor_lost() -> void:
	_store.write(SaveStore.Slot.AUTO, _sample(5, 1.0))
	_spoil(SaveStore.Slot.AUTO, "{\"version\": 99}")
	assert_eq(_store.latest(), null)
	assert_true(_store.has_problem())
	_store.write(SaveStore.Slot.AUTO, _sample(6, 2.0))
	assert_true(FileAccess.file_exists(_store.path_of(SaveStore.Slot.AUTO) + ".newer"))


func test_failed_write_is_reported() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	_spoil(SaveStore.Slot.MANUAL, "zwykły plik")
	assert_false(JsonFile.write(_store.path_of(SaveStore.Slot.MANUAL).path_join("x.json"), {}), "katalog to plik")


func test_tools_and_dev_starts_never_use_the_real_directory() -> void:
	assert_eq(SaveStore.dir_for(false, false), SaveStore.REAL_DIR)
	assert_eq(SaveStore.dir_for(true, false), SaveStore.TEST_DIR)
	assert_eq(SaveStore.dir_for(true, true), SaveStore.TEST_DIR)
	assert_eq(SaveStore.dir_for(false, true), SaveStore.DEV_DIR)
