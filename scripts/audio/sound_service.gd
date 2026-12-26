extends Node
## Autoload „Sound”: muzyka, odgłosy miejsc i efekty. Muzyki nikt nie włącza ręcznie: serwis co klatkę patrzy,
## jaka scena jest na ekranie i czy trwa walka, i pyta Soundtrack, co ma grać. Po walce utwór mapy gra dalej
## od miejsca, w którym przerwał. Efekt: Sound.play(&"coin"); klawisz w menu: Sound.menu(event).
## Pliki robią skrypty z tools/audio/.

const SOUNDTRACK: Soundtrack = preload("res://data/audio/soundtrack.tres")
const MUSIC := "res://assets/audio/music/%s.res"
const PLACES := "res://assets/audio/places/%s.res"
const EFFECTS := "res://assets/audio/effects/%s.res"
const MUSIC_BUS := &"Music"
const EFFECTS_BUS := &"Effects"
const VOICES := 8  ## tyle efektów naraz; kolejny przerywa najstarszy
const FADE_TIME := 0.8
const BATTLE_FADE_TIME := 0.15  ## walka zaczyna się nagle
const SILENT := 0.0001

var music_volume := Volume.DEFAULT:
	set(value):
		music_volume = Volume.clamped(value)
		_apply(MUSIC_BUS, music_volume)
var effects_volume := Volume.DEFAULT:
	set(value):
		effects_volume = Volume.clamped(value)
		_apply(EFFECTS_BUS, effects_volume)

var _track := ""
var _place := ""
var _music: AudioStreamPlayer
var _ambience: AudioStreamPlayer
var _voices: Array[AudioStreamPlayer] = []
var _next_voice := 0
var _positions := {}  # utwór -> sekunda, w której przerwał


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOICES:
		_voices.append(_make_player(EFFECTS_BUS))
	music_volume = music_volume
	effects_volume = effects_volume


## Zamyka grające dźwięki, żeby gra kończyła się czysto.
func _exit_tree() -> void:
	for child in get_children():
		(child as AudioStreamPlayer).stop()
		(child as AudioStreamPlayer).stream = null


func _process(_delta: float) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return  # w trakcie zmiany mapy gra dalej to samo
	var battle := _battle()
	_switch_music(SOUNDTRACK.music_for(scene.scene_file_path, battle), battle)
	_switch_place(SOUNDTRACK.place_for(scene.scene_file_path))


## Gra efekt z assets/audio/effects/.
func play(effect: StringName) -> void:
	var voice := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	voice.stream = load(EFFECTS % effect)
	voice.play()


## Dźwięk klawisza, który właśnie zadziałał w menu.
func menu(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		play(&"confirm")
	elif event.is_action_pressed("ui_cancel"):
		play(&"cancel")
	else:
		play(&"cursor")


## Utwór, który teraz gra (pusty = cisza).
func current_track() -> String:
	return _track


func _battle() -> Soundtrack.Mood:
	var battle := get_tree().get_first_node_in_group("battles") as Battle
	return battle.mood() if battle else Soundtrack.Mood.NONE


func _switch_music(track: String, battle: Soundtrack.Mood) -> void:
	if track == _track:
		return
	var fade := FADE_TIME if battle == Soundtrack.Mood.NONE else BATTLE_FADE_TIME
	if _music:
		_positions[_track] = _music.get_playback_position()
		_fade_out(_music, fade)
	_track = track
	_music = _start(MUSIC % track, MUSIC_BUS, fade, _resume_position(track)) if not track.is_empty() else null


## Muzyka walki zawsze od początku, reszta tam, gdzie przerwała.
func _resume_position(track: String) -> float:
	return 0.0 if track in [SOUNDTRACK.battle_music, SOUNDTRACK.boss_music] else _positions.get(track, 0.0)


func _switch_place(place: String) -> void:
	if place == _place:
		return
	if _ambience:
		_fade_out(_ambience, FADE_TIME)
	_place = place
	_ambience = _start(PLACES % place, EFFECTS_BUS, FADE_TIME, 0.0) if not place.is_empty() else null


func _start(path: String, bus: StringName, fade: float, from: float) -> AudioStreamPlayer:
	var player := _make_player(bus)
	player.stream = load(path)
	player.volume_linear = SILENT
	player.play(from)
	_tween(player, 1.0, fade)
	return player


func _fade_out(player: AudioStreamPlayer, fade: float) -> void:
	_tween(player, SILENT, fade).tween_callback(player.queue_free)


func _tween(player: AudioStreamPlayer, volume: float, time: float) -> Tween:
	var tween := player.create_tween().set_ignore_time_scale()  # tempo gry nie zmienia muzyki
	tween.tween_property(player, "volume_linear", volume, time)
	return tween


func _make_player(bus: StringName) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _apply(bus: StringName, volume: int) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus), Volume.to_linear(volume))
