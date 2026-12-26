extends TestCase
## Dźwięk: każde miejsce i każdy efekt ma swój plik, dobór muzyki, głośność.

const TRACKS: Soundtrack = preload("res://data/audio/soundtrack.tres")
const RETURNING: Array[String] = ["battle_sound.gd", "talk_rule.gd", "offer.gd", "rest_offer.gd"]  ## oddają nazwę efektu
const SCENES: Array[String] = ["res://scenes/world/", "res://scenes/intro/", "res://scenes/title/"]


func test_every_place_has_music_that_loops() -> void:
	for dir in SCENES:
		for file in DirAccess.get_files_at(dir):
			if file.get_extension() == "tscn":
				var track := TRACKS.music_for(dir + file, Soundtrack.Mood.NONE)
				_check_loop(Sound.MUSIC % track, file)
	for track: String in [TRACKS.battle_music, TRACKS.boss_music]:
		_check_loop(Sound.MUSIC % track, track)
	for place: String in TRACKS.places.values():
		_check_loop(Sound.PLACES % place, place)


func test_battle_changes_the_music() -> void:
	var map := "res://scenes/world/village.tscn"
	assert_eq(TRACKS.music_for(map, Soundtrack.Mood.NORMAL), "battle")
	assert_eq(TRACKS.music_for(map, Soundtrack.Mood.BOSS), "boss")
	assert_eq(TRACKS.music_for(map, Soundtrack.Mood.OVER), "", "gra fanfara")
	assert_eq(TRACKS.place_for("res://scenes/world/inn.tscn"), "")


## Wszystkie nazwy efektów z kodu i z umiejętności.
func test_every_used_effect_exists() -> void:
	var names := {}
	var played := RegEx.create_from_string("Sound\\.play\\(.*\\)")
	var returned := RegEx.create_from_string("return .*&\".*")
	var quoted := RegEx.create_from_string("&\"([a-z_]+)\"")
	for path in _scripts("res://scripts"):
		var text := FileAccess.get_file_as_string(path)
		for line in played.search_all(text) + (returned.search_all(text) if RETURNING.has(path.get_file()) else []):
			for found in quoted.search_all(line.get_string()):
				names[found.get_string(1)] = true
	for file in DirAccess.get_files_at("res://data/skills"):
		var skill := load("res://data/skills/" + file) as Skill
		names[String(BattleSound.of_action(skill))] = true
	assert_true(names.size() > 15, "znalezione efekty: %d" % names.size())
	for effect: String in names:
		assert_true(ResourceLoader.exists(Sound.EFFECTS % effect), effect)


func test_strike_sounds() -> void:
	var hit := StrikeResult.new()
	assert_eq(BattleSound.of_strike(hit, &"slash"), &"slash")
	assert_eq(BattleSound.of_strike(hit, &"spark"), &"hit")
	hit.critical = true
	assert_eq(BattleSound.of_strike(hit, &"slash"), &"critical")
	hit.broke_guard = true
	assert_eq(BattleSound.of_strike(hit, &"slash"), &"shatter")


func test_volume_goes_from_silence_to_full() -> void:
	assert_eq(Volume.to_linear(0), 0.0)
	assert_eq(Volume.to_linear(Volume.MAX), 1.0)
	assert_eq(Volume.to_linear(99), 1.0)
	assert_true(Volume.to_linear(3) < Volume.to_linear(4))


func _check_loop(path: String, who: String) -> void:
	assert_true(ResourceLoader.exists(path), "%s: brak %s" % [who, path])
	if ResourceLoader.exists(path):
		assert_eq((load(path) as AudioStreamWAV).loop_mode, AudioStreamWAV.LOOP_FORWARD, path)


func _scripts(dir: String) -> PackedStringArray:
	var found := PackedStringArray()
	for file in DirAccess.get_files_at(dir):
		if file.get_extension() == "gd":
			found.append(dir.path_join(file))
	for child in DirAccess.get_directories_at(dir):
		found.append_array(_scripts(dir.path_join(child)))
	return found
