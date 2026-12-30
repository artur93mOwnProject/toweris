class_name SettingRows
extends RefCounted
## Ustawienia gracza jako wiersze menu: napis z wartością i zmiana o krok. Wspólne dla zakładki System
## i ustawień na ekranie tytułowym. Każda zmiana od razu trafia do pliku ustawień.

enum Setting { LANGUAGE, SCREEN, BATTLES, MUSIC, EFFECTS }

const ALL: Array[Setting] = [Setting.LANGUAGE, Setting.SCREEN, Setting.BATTLES, Setting.MUSIC, Setting.EFFECTS]


## Nazwa pliku ikony i końcówka klucza opisu (SYSTEM_INFO_…).
const ICONS: Dictionary[Setting, String] = {
	Setting.LANGUAGE: "language", Setting.SCREEN: "screen", Setting.BATTLES: "battles", Setting.MUSIC: "music", Setting.EFFECTS: "effects",
}
const TEXTS: Dictionary[Setting, String] = {
	Setting.LANGUAGE: "SYSTEM_LANGUAGE", Setting.SCREEN: "SYSTEM_SCREEN", Setting.BATTLES: "SYSTEM_BATTLES", Setting.MUSIC: "SYSTEM_MUSIC", Setting.EFFECTS: "SYSTEM_EFFECTS",
}
const VALUE := "< %s >"


## Cały wiersz: „Muzyka: < 7 >”.
static func text(setting: Setting) -> String:
	return "%s: %s" % [title(setting), value(setting)]


static func title(setting: Setting) -> String:
	return _tr(TEXTS[setting])


static func value(setting: Setting) -> String:
	match setting:
		Setting.LANGUAGE:
			return VALUE % _tr("LANGUAGE_NAME")
		Setting.SCREEN:
			return VALUE % _tr("SYSTEM_FULLSCREEN" if WindowMode.is_fullscreen() else "SYSTEM_WINDOW")
		Setting.BATTLES:
			return VALUE % _tr("SYSTEM_ON" if Game.random_battles else "SYSTEM_OFF")
		Setting.MUSIC:
			return VALUE % str(Sound.music_volume)
	return VALUE % str(Sound.effects_volume)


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
