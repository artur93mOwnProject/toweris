extends Node
## Autoload „SaveService”: zapis i wczytanie gry oraz ustawienia gracza. Zapis gracza robi menu (System),
## autozapis: wejście na każdą mapę, a na mapie (FloorMap) koniec zadania i pokonany strażnik albo boss.
## Pliki i ich format: SaveStore i SaveCodec.

var _store: SaveStore
var _dir := ""


func _ready() -> void:
	Game.map_entered.connect(autosave)


## Wybiera katalog zapisów i wczytuje ustawienia (raz). Dopiero przy pierwszym użyciu, bo wcześniej
## nie wiadomo, od której sceny gra wystartowała.
func open() -> void:
	if _store:
		return
	var tree := get_tree()
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	var direct := tree.current_scene != null \
			and tree.current_scene.scene_file_path != ResourceUID.ensure_path(main_scene)
	var dev := OS.is_debug_build() and (direct or DevStart.from_args(OS.get_cmdline_user_args()) != null)
	_dir = SaveStore.dir_for(tree.get_script() != null, dev)
	_store = SaveStore.new(_dir)
	_apply_settings()


## Zapis na życzenie gracza; false = nie udało się.
func save_game(map: String, cell: Vector2i, facing: Vector2i) -> bool:
	return _write(SaveStore.Slot.MANUAL, map, cell, facing)


func autosave(map: String, cell: Vector2i, facing: Vector2i) -> void:
	if not _write(SaveStore.Slot.AUTO, map, cell, facing):
		push_warning("Autozapis się nie udał")


## Najnowszy zapis albo null.
func latest() -> SaveData:
	open()
	return _store.latest()


func has_problem() -> bool:
	open()
	return _store.has_problem()


## Zapisuje bieżące ustawienia (po każdej zmianie języka, losowych walk, tempa albo głośności).
func save_settings() -> void:
	open()
	var settings := GameSettings.new()
	settings.locale = TranslationServer.get_locale()
	settings.random_battles = Game.random_battles
	settings.fullscreen = WindowMode.is_fullscreen()
	settings.battle_speed = GameSpeed.chosen(SpeedRule.Context.BATTLE)
	settings.travel_speed = GameSpeed.chosen(SpeedRule.Context.TRAVEL)
	settings.music_volume = Sound.music_volume
	settings.effects_volume = Sound.effects_volume
	if not JsonFile.write(_dir.path_join(GameSettings.FILE), settings.to_dict()):
		push_warning("Zapis ustawień się nie udał")


func _write(slot: SaveStore.Slot, map: String, cell: Vector2i, facing: Vector2i) -> bool:
	open()
	var data := Game.snapshot(map, cell, facing)
	data.saved_at = Time.get_unix_time_from_system()
	return _store.write(slot, data)


func _apply_settings() -> void:
	var path := _dir.path_join(GameSettings.FILE)
	if not FileAccess.file_exists(path):
		return
	var settings := GameSettings.from_dict(JsonFile.read(path), TranslationServer.get_loaded_locales())
	if not settings.locale.is_empty():
		TranslationServer.set_locale(settings.locale)
	Game.random_battles = settings.random_battles
	WindowMode.set_fullscreen(settings.fullscreen)
	GameSpeed.choose(SpeedRule.Context.BATTLE, settings.battle_speed)
	GameSpeed.choose(SpeedRule.Context.TRAVEL, settings.travel_speed)
	Sound.music_volume = settings.music_volume
	Sound.effects_volume = settings.effects_volume
