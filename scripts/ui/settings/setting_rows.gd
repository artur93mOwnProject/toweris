class_name SettingRows
extends RefCounted
## Ustawienia gracza jako wiersze menu: napis z wartością i zmiana o krok. Wspólne dla zakładki System
## i ustawień na ekranie tytułowym. Każda zmiana od razu trafia do pliku ustawień.

enum Setting { LANGUAGE, SCREEN, BATTLES, MUSIC, EFFECTS }

const ALL: Array[Setting] = [Setting.LANGUAGE, Setting.SCREEN, Setting.BATTLES, Setting.MUSIC, Setting.EFFECTS]


static func text(setting: Setting) -> String:
	match setting:
		Setting.LANGUAGE:
			return _tr("SYSTEM_LANGUAGE") % _tr("LANGUAGE_NAME")
		Setting.SCREEN:
			return _tr("SYSTEM_SCREEN") % _tr("SYSTEM_FULLSCREEN" if WindowMode.is_fullscreen() else "SYSTEM_WINDOW")
		Setting.BATTLES:
			return _tr("SYSTEM_BATTLES") % _tr("SYSTEM_ON" if Game.random_battles else "SYSTEM_OFF")
		Setting.MUSIC:
			return _tr("SYSTEM_MUSIC") % Sound.music_volume
	return _tr("SYSTEM_EFFECTS") % Sound.effects_volume


## Zmienia ustawienie o `step` (-1 albo 1); przełączniki mają tylko dwie wartości.
static func change(setting: Setting, step: int) -> void:
	match setting:
		Setting.LANGUAGE:
			var locales := TranslationServer.get_loaded_locales()
			TranslationServer.set_locale(locales[posmod(locales.find(TranslationServer.get_locale()) + step, locales.size())])
		Setting.SCREEN:
			WindowMode.set_fullscreen(not WindowMode.is_fullscreen())
		Setting.BATTLES:
			Game.random_battles = not Game.random_battles
		Setting.MUSIC:
			Sound.music_volume += step
		Setting.EFFECTS:
			Sound.effects_volume += step
	SaveService.save_settings()


static func _tr(key: String) -> String:
	return TranslationServer.translate(key)
