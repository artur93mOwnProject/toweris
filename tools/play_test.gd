extends SceneTree
## Test gry z symulowanymi klawiszami: uruchamia scenę, wykonuje scenariusz,
## robi zrzuty ekranu i wypisuje, gdzie stoi bohater.
## Używane przez skill /zagraj-test.
##
## Uruchomienie (z oknem, bo zrzuty wymagają renderowania):
##   godot --path . --script res://tools/play_test.gd -- <katalog_na_zrzuty> "<scenariusz>" [scena]
##
## Scenariusz to komendy oddzielone spacjami:
##   up:5 / down:5 / left:5 / right:5   trzymaj kierunek, aż bohater zrobi 5 kroków (albo utknie)
##   start:14,16                         przenieś bohatera od razu na kratkę (test od miejsca, które sprawdzamy)
##   wait:30                            odczekaj 30 klatek
##   shot:nazwa                          zrzut ekranu do <katalog>/nazwa.png
##   overview:nazwa                      zrzut całej mapy naraz (kamera oddalona), potem kamera wraca do bohatera
##   hold:move_right / release:move_right  wciśnij / puść akcję na stałe (np. chód w trakcie nagrywania)
##   film:nazwa,1000                     nagraj 1000 ms jako klatki 60 kl./s (<katalog>/nazwa_000.png ...),
##                                       do oglądania płynności ruchu i animacji
##   cell:21,16                          sprawdź, czy bohater stoi na tej kratce (inaczej FAIL)
##   still                               potwory przestają krążyć (test jest powtarzalny)
##   encounter                           następny krok zacznie losową walkę (mapa świata)
##   battles:off / battles:on            wyłącz / włącz losowe walki
##   monsters:4                          sprawdź, ile potworów zostało na mapie (inaczej FAIL)
##   log                                 wypisz, gdzie stoją potwory, ile jest złota i ile HP ma drużyna
##   accept                              naciśnij Enter (ui_accept) raz, np. wybór komendy w walce
##   press:ui_cancel                     naciśnij raz dowolną akcję (np. Esc = menu, move_down w menu,
##                                       tab_next / tab_prev = zakładki menu, map = zakładka mapy)
##   pad:0                               naciśnij raz przycisk pada (0 = A, 1 = B, 4 = Back, 9/10 = LB/RB)
##   tilt:1,0                            wychyl lewą gałkę na chwilę i puść (x,y od -1 do 1)
##   flag:quest_firewood                 ustaw flagę fabularną (test od środka fabuły, bez przechodzenia całości)
##   locale:pl                           zmień język gry (np. zrzuty po polsku; domyślnie en)
##   give:firewood                       daj przedmiot z data/items/<nazwa>.tres do plecaka
##   equip:axe                           daj przedmiot z data/items/<nazwa>.tres i załóż go bohaterowi
##   hp:1                                ustaw HP bohatera (np. żeby sprawdzić przegraną walkę)
##   learn:cleave                        naucz bohatera umiejętności z data/skills/<nazwa>.tres
##   skills:20                           naucz bohatera N próbnych umiejętności (po kolei z każdego płatka),
##                                       np. do sprawdzenia długiej listy w walce
##   see:Skill                           czekaj (bez naciskania), aż na ekranie pojawi się napis, np. menu walki
##   gold:40                             dołóż złota do portfela (sklep, nauczyciel)
##   xp:10                               daj bohaterowi PD (np. 10 = 2. poziom, jak po strażnikach w lesie)
##   fight                               w trwającej walce naciskaj Enter (płatek Ataku), aż walka się skończy;
##                                       na potwora w pancerzu używa ciosu rozbijającego pancerz, jeśli może;
##                                       przy kilku potworach kolejny Enter potwierdza cel (pierwszy od lewej)
##   duel                                jak fight, ale czyta zamiary (Obrona, gdy ktoś szykuje cios do przełamania)
##                                       i używa pełnego paska Crux; wypisuje HP przy każdym wyborze
##   team                                walka we dwóch rozsądnie (tools/team_player.gd): Obrona, zrywanie korzeni, przerywanie
##                                       ciosów we dwóch i z daleka, umiejętności i wspólna technika; wypisuje każdy ruch
##   intents                             pokaż w trwającej walce ikony zamiarów: wszyscy szykują cios, ostatni przełamany, bohater otruty
##   limit:180                           podnieś bezpiecznik testu do tylu sekund (długa walka z bossem)
##   flee                                w trwającej walce trzymaj Q+E (ucieczka), aż walka się skończy (ucieczka
##                                       jest losowa, więc próbuje do skutku)
##   keep                                (tylko jako pierwsza) zostaw zapisy gry z poprzedniej próby, np. żeby
##                                       sprawdzić „Kontynuuj” po ponownym uruchomieniu; bez tego są kasowane
##   dialog                              naciskaj Enter, aż trwający dialog się skończy (np. narracja na starcie
##                                       sceny; bez tego ruch nie działa, bo dialog zatrzymuje świat)
##   map:forest_1                        czekaj, aż gra przejdzie na mapę (scena, której ścieżka zawiera tekst)
##   until:level                         naciskaj Enter, aż na ekranie pojawi się widoczny napis z tym tekstem
##                                       (np. komunikat w walce; potem shot). Liczenie klatek jest zawodne,
##                                       bo bez vsync klatki lecą znacznie szybciej niż 60 na sekundę.
## Spotkania z potworami są wypisywane same (BATTLE ...), jeśli scena ma sygnał battle_started.
## Domyślna scena: główna scena projektu.
## Kod wyjścia: 0 = wszystko OK, 1 = jakiś FAIL.

const MOVES := {"up": "move_up", "down": "move_down", "left": "move_left", "right": "move_right"}
const STUCK_MSEC := 600  # tyle bez kroku = bohater utknął (czas, bo bez vsync klatki lecą szybciej niż 60/s)
const TIMEOUT_SEC := 60.0  # bezpiecznik: test nigdy nie wisi dłużej (dłuższy ustawia komenda limit)
## Nazwy wyników walki w logu, w kolejności Battle.Result (WON, LOST, FLED).
const BATTLE_RESULT_NAMES: Array[String] = ["wygrana", "przegrana", "ucieczka"]

var _failed := false
var _scene: Node
var _hero: Node
var _held_action := ""
var _steps := 0
var _want := 0
var _deadline_msec := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("Użycie: -- <katalog_na_zrzuty> \"<scenariusz>\" [scena]")
		quit(1)
		return
	# Każda próba zaczyna bez zapisów z poprzedniej; komenda `keep` na początku je zostawia (test wczytania).
	if not args[1].begins_with("keep"):
		_clear_saves()
	var scene_path: String = args[2] if args.size() > 2 else ProjectSettings.get_setting("application/run/main_scene")
	var scene: Node = (load(scene_path) as PackedScene).instantiate()
	root.add_child(scene)
	current_scene = scene  # żeby zmiana piętra (change_scene_to_file) działała jak w grze
	_deadline_msec = Time.get_ticks_msec() + int(TIMEOUT_SEC * 1000)
	_run(scene, args[0], args[1].split(" ", false))


func _process(_delta: float) -> bool:
	if _deadline_msec > 0 and Time.get_ticks_msec() > _deadline_msec:
		_deadline_msec = 0
		printerr("FAIL: test przekroczył limit czasu")
		quit(1)
	return false


## Kasuje zapisy prób (tylko katalog testowy, nigdy prawdziwe zapisy gracza).
func _clear_saves() -> void:
	if DirAccess.dir_exists_absolute(SaveStore.TEST_DIR):
		for file in DirAccess.get_files_at(SaveStore.TEST_DIR):
			DirAccess.remove_absolute(SaveStore.TEST_DIR.path_join(file))


func _run(scene: Node, out_dir: String, commands: PackedStringArray) -> void:
	DirAccess.make_dir_recursive_absolute(out_dir)
	_bind(scene)
	await _frames(10)
	if _hero:
		print("START cell=%s" % _hero.cell)

	for command in commands:
		var parts := command.split(":", true, 1)
		var verb := parts[0]
		var arg := parts[1] if parts.size() > 1 else ""
		if current_scene != _scene and current_scene != null:
			_bind(current_scene)  # gra zmieniła mapę
		if MOVES.has(verb) or verb in ["start", "cell"]:
			if _hero == null:
				printerr("FAIL: %s na scenie bez bohatera" % command)
				_failed = true
				continue
		if MOVES.has(verb):
			_want = int(arg) if arg != "" else 1
			_steps = 0
			var before: Vector2i = _hero.cell
			_held_action = MOVES[verb]
			var last := 0
			var last_step := Time.get_ticks_msec()
			while _steps < _want and Time.get_ticks_msec() - last_step < STUCK_MSEC and is_instance_valid(_hero):
				# Ponawiaj wciśnięcie: utrata fokusu okna kasuje wciśnięte klawisze.
				if _held_action != "" and not Input.is_action_pressed(_held_action):
					_action(_held_action, true)
				await process_frame
				if _steps != last:
					last = _steps
					last_step = Time.get_ticks_msec()
			_release()
			if not is_instance_valid(_hero):
				print("%s: bohater zniknął ze sceny (zmiana mapy?)" % command)
				continue
			while _hero.get("_moving"):
				await process_frame
			var note := "" if _steps >= _want else " (utknął po %d krokach)" % _steps
			print("%s: %s -> %s, kroki %d/%d%s" % [command, before, _hero.cell, _steps, _want, note])
		elif verb == "map":
			# czekaj na zmianę mapy (wygaszenie ekranu) i nową scenę o nazwie zawierającej arg
			var ok_f := false
			for i in 5000:
				var cs := current_scene
				if cs != null and cs.is_node_ready() and cs.scene_file_path.findn(arg) != -1:
					if cs != _scene:
						_bind(cs)
					ok_f = true
					break
				await process_frame
			var game := root.get_node_or_null("Game")
			while game and game.get("changing_map"):  # koniec rozjaśniania ekranu
				await process_frame
			if current_scene != _scene and current_scene != null:
				_bind(current_scene)  # start `--fight` wczytuje tę samą mapę jeszcze raz
			_failed = _failed or not ok_f
			print("%s map: %s" % ["OK" if ok_f else "FAIL", _scene.scene_file_path])
		elif verb == "start":
			var sxy := arg.split(",")
			_hero.place_at(Vector2i(int(sxy[0]), int(sxy[1])))
			await _frames(2)
			print("START cell=%s (przeniesiony)" % _hero.cell)
		elif verb == "still":
			for m in get_nodes_in_group("monsters"):
				m.set("wander", false)
			print("STILL potwory stoją")
		elif verb == "encounter":
			(_scene.find_children("*", "RandomEncounters", false, false)[0] as Node).call("force_next")
			print("ENCOUNTER następny krok zacznie walkę")
		elif verb == "battles":
			root.get_node("Game").set("random_battles", arg == "on")
			print("BATTLES losowe walki: ", arg)
		elif verb == "monsters":
			await _frames(2)  # queue_free usuwa potwora dopiero w kolejnej klatce
			var count := get_nodes_in_group("monsters").size()
			var ok_m := count == int(arg)
			_failed = _failed or not ok_m
			print("%s monsters: oczekiwano %s, jest %d" % ["OK" if ok_m else "FAIL", arg, count])
		elif verb == "log":
			for m in get_nodes_in_group("monsters"):
				print("  %s cell=%s" % [m.name, m.get("cell")])
			print("  złoto %d" % root.get_node("Game").get("wallet").gold)
			for member in _scene.get("party") if _scene.get("party") != null else []:
				print("  %s poz. %d, PD %d (do awansu %d), HP %d/%d, SP %d/%d" % [member.display_name(), member.level,
						member.xp, member.xp_to_next_level(), member.hp, member.max_hp(), member.sp, member.max_sp()])
		elif verb == "flag":
			root.get_node("Game").call("set_flag", arg)
		elif verb == "locale":
			TranslationServer.set_locale(arg)
		elif verb == "give":
			root.get_node("Game").get("inventory").add(load("res://data/items/%s.tres" % arg))
		elif verb == "equip":
			var game := root.get_node("Game")
			var item: Item = load("res://data/items/%s.tres" % arg)
			game.get("inventory").add(item)
			var party: Array = game.get("party")
			if party.is_empty() or not party[0].equipment.equip(item, game.get("inventory")):
				printerr("FAIL: nie udało się założyć %s" % arg)
				_failed = true
		elif verb == "hp":
			var wounded: Array = root.get_node("Game").get("party")
			if not wounded.is_empty():
				wounded[0].hp = clampi(int(arg), 1, wounded[0].max_hp())
		elif verb == "gold":
			root.get_node("Game").get("wallet").add(int(arg))
		elif verb == "xp":
			var heroes: Array = root.get_node("Game").get("party")
			if not heroes.is_empty():
				heroes[0].gain_xp(int(arg))
		elif verb == "learn":
			var party: Array = root.get_node("Game").get("party")
			if party.is_empty():
				printerr("FAIL: brak drużyny do nauki %s" % arg)
				_failed = true
			else:
				party[0].learn(load("res://data/skills/%s.tres" % arg))
		elif verb == "skills":
			var party: Array = root.get_node("Game").get("party")
			party[0].bloom_stage = SkillLoadout.STAGES - 1  # rozkwit: miejsce na 8 umiejętności w płatku
			for i in int(arg):
				var skill := Skill.new()
				skill.display_name = "Test skill %d" % (i + 1)
				skill.description = "Test skill %d" % (i + 1)
				skill.sp_cost = i % 6
				skill.petal = Petal.ORDER[i % Petal.ORDER.size()]
				skill.element = i % Element.Kind.size() as Element.Kind  # 1. bez żywiołu, 2. ogień, 3. woda…
				party[0].skills.learn(skill, party[0].bloom_stage)  # także obce żywioły
		elif verb == "crux":
			var crew: Array = root.get_node("Game").get("party")
			crew[0].crux.value = int(arg)  # w trwającej walce: walka zeruje pasek na starcie
			print("CRUX pasek %s" % arg)
		elif verb == "intents":
			for battle in get_nodes_in_group("battles"):
				var enemies: Array = battle.get("_enemies")
				for enemy: Battler in enemies:
					enemy.charge.charging = true
				enemies.back().charge.shatter()
				battle.get("_party")[0].status.add(StatusSet.Kind.POISONED, 3, 4)
				battle.call("_refresh")
		elif verb == "points":
			var crew2: Array = root.get_node("Game").get("party")
			crew2[0].skill_points = int(arg)
			print("POINTS %s" % arg)
		elif verb == "keep":
			print("KEEP zapisy z poprzedniej próby")
		elif verb == "press":
			await _tap(arg, 2)
		elif verb == "pad":
			await _pad_button(int(arg))
		elif verb == "tilt":
			await _tilt(arg)
		elif verb == "accept":
			await _tap("ui_accept", 2)
		elif verb == "limit":
			_deadline_msec = Time.get_ticks_msec() + int(arg) * 1000
		elif verb == "fight" or verb == "duel":
			if not _scene.get("in_battle"):
				printerr("FAIL: %s bez trwającej walki" % verb)
				_failed = true
			var presses := 0
			while _scene.get("in_battle"):
				# Potwór w pancerzu: Umiejętności → cios rozbijający z listy, inaczej Enter = Atak.
				# Przy wyborze celu kwiat nie czeka na komendę, więc ten sam Enter potwierdza wskazany cel.
				if verb == "duel" and _choosing_command(root):
					_log_duel(root)
				if verb == "duel" and _should_defend(root):
					for step: String in ["move_right", "move_right", "ui_accept"]:
						await _tap(step, 4)
				elif verb == "duel" and _crux_ready(root):
					for step: String in ["crux", "ui_accept"]:
						await _tap(step, 4)
				elif _guard_breaker(root) >= 0:
					var steps: Array[String] = ["move_right", "ui_accept"]
					for i in _guard_breaker(root):
						steps.append("move_down")
					steps.append("ui_accept")
					for step in steps:
						await _tap(step, 4)
				elif verb == "fight" or _choosing_command(root) or _waits_for_enter(root):
					await _tap("ui_accept")
				presses += 1
				await _frames(10)
			print("FIGHT koniec po %d naciśnięciach Enter" % presses)
		elif verb == "team":
			await _play_team(root)
		elif verb == "flee":
			if not _scene.get("in_battle"):
				printerr("FAIL: flee bez trwającej walki")
				_failed = true
			var tries := 0
			while _scene.get("in_battle"):
				# Ucieczka nie ma płatka: gdy kwiat czeka na komendę, przytrzymaj Q+E (FleeHold.TIME).
				if _choosing_command(root):
					_action("flee_left", true)
					_action("flee_right", true)
					await create_timer(FleeHold.TIME + 0.5, true, false, true).timeout  # prawdziwy czas, też przy ×3
					_action("flee_left", false)
					_action("flee_right", false)
					tries += 1
				await _frames(10)
			print("FLEE koniec po %d próbach" % tries)
		elif verb == "dialog":
			var service := root.get_node_or_null("DialogueService")
			if service == null or not service.get("is_playing"):
				printerr("FAIL: dialog bez trwającego dialogu")
				_failed = true
			var dialog_presses := 0
			while service and service.get("is_playing"):
				await _tap("ui_accept")
				dialog_presses += 1
				await _frames(10)
			print("DIALOG koniec po %d naciśnięciach Enter" % dialog_presses)
		elif verb == "until" or verb == "see":
			var found := false
			for i in 5000:  # bezpiecznik testu (60 s) i tak przerwie
				if _visible_text(root, arg):
					found = true
					break
				if verb == "until" and i % 12 == 0:
					await _tap("ui_accept")
				await process_frame
			_failed = _failed or not found
			print("%s %s: napis '%s'%s" % ["OK" if found else "FAIL", verb, arg, "" if found else " nie pojawił się"])
		elif verb == "wait":
			await _frames(int(arg))
		elif verb == "shot":
			# Wymuś narysowanie klatki: zasłonięte okno (macOS) nie rysuje samo i zrzut byłby stary.
			await _frames(2)
			RenderingServer.force_draw(false)
			var path := out_dir.path_join(arg + ".png")
			root.get_texture().get_image().save_png(path)
			print("SHOT %s" % path)
		elif verb == "hold":
			_action(arg, true)
		elif verb == "release":
			_action(arg, false)
		elif verb == "film":
			await _film(out_dir, arg)
		elif verb == "overview":
			await _overview(out_dir.path_join(arg + ".png"))
		elif verb == "cell":
			var xy := arg.split(",")
			var expected := Vector2i(int(xy[0]), int(xy[1]))
			var ok: bool = _hero.cell == expected
			_failed = _failed or not ok
			print("%s cell: oczekiwano %s, jest %s" % ["OK" if ok else "FAIL", expected, _hero.cell])
		else:
			printerr("FAIL: nieznana komenda '%s'" % command)
			_failed = true

	var where := "cell=%s facing=%s" % [_hero.cell, _hero.facing] if is_instance_valid(_hero) else "bez bohatera"
	print("END %s -> %s" % [where, "FAIL" if _failed else "OK"])
	quit(1 if _failed else 0)


## Zrzut całej mapy: tymczasowa kamera na środku warstwy Ground, przybliżenie dopasowane do ekranu.
func _overview(path: String) -> void:
	var ground := _scene.get_node_or_null("Ground") as TileMapLayer
	if ground == null:
		printerr("FAIL: overview bez warstwy Ground")
		_failed = true
		return
	var used := ground.get_used_rect()
	var rect := Rect2(Vector2(used.position) * 16.0, Vector2(used.size) * 16.0)
	var view := Vector2(root.get_visible_rect().size)
	var cam := Camera2D.new()
	cam.position = rect.get_center()
	var z := minf(view.x / rect.size.x, view.y / rect.size.y)
	cam.zoom = Vector2(z, z)
	_scene.add_child(cam)
	cam.make_current()
	await _frames(3)
	RenderingServer.force_draw(false)
	root.get_texture().get_image().save_png(path)
	print("SHOT %s" % path)
	cam.queue_free()
	var hero_cam := _hero.get_node_or_null("Camera") as Camera2D
	if hero_cam:
		hero_cam.make_current()


## Podpina test pod scenę (na starcie i po zmianie mapy). Scena bez bohatera (np. intro) też jest OK:
## komendy ruchu zgłoszą wtedy FAIL.
func _bind(scene: Node) -> void:
	_scene = scene
	_hero = _find_hero(scene)
	if _hero == null:
		print("SCENE %s (bez bohatera)" % scene.scene_file_path)
		return
	_hero.connect("stepped", _on_stepped)
	if scene.has_signal("battle_started"):
		scene.connect("battle_started", func(m: Node) -> void: print("BATTLE z %s na %s" % [m.name, m.get("cell")]))
		scene.connect("battle_finished", func(m: Node, result: int) -> void:
			print("BATTLE koniec (%s): %s" % [m.name, BATTLE_RESULT_NAMES[result]]))
	print("SCENE %s" % scene.scene_file_path)


func _on_stepped(_cell: Vector2i) -> void:
	_steps += 1
	if _steps >= _want:
		_release()  # puść od razu, zanim bohater zacznie kolejny krok


func _release() -> void:
	if _held_action != "":
		Input.action_release(_held_action)
		_action(_held_action, false)
		_held_action = ""


func _visible_text(node: Node, text: String) -> bool:
	if node is Label and node.is_visible_in_tree() and node.text.findn(text) != -1:
		return true
	for child in node.get_children():
		if _visible_text(child, text):
			return true
	return false


func _find_hero(node: Node) -> Node:
	if node.has_signal("stepped"):
		return node
	for child in node.get_children():
		var found := _find_hero(child)
		if found:
			return found
	return null


func _action(action: String, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


## Naciśnięcie klawisza: wciśnij, przytrzymaj 2 klatki, puść, potem odczekaj `after` klatek.
func _tap(action: String, after := 0) -> void:
	_action(action, true)
	await _frames(2)
	_action(action, false)
	await _frames(after)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


## Czy kwiat walki czeka teraz na komendę.
func _choosing_command(root: Node) -> bool:
	for node in root.find_children("*", "", true, false):
		if _is_flower(node):
			return node.is_choosing_command()
	return false


## Czy menu czeka na komendę, a któryś potwór szykuje cios, który Obrona przełamuje.
func _should_defend(root: Node) -> bool:
	if not _choosing_command(root):
		return false
	return _battle_node(root).get("_enemies").any(func(e: Battler) -> bool:
		return e.is_alive() and e.is_charging() and e.charge.move.is_answered_by_brace())


## Czy gra czeka na Enter poza kwiatem: wybór celu albo dialog. `duel` nie naciska go na ślepo, bo Enter
## trafiłby w otwierający się kwiat i wybrał Atak zamiast Obrony.
func _waits_for_enter(root: Node) -> bool:
	return root.get_node("DialogueService").get("is_playing") or _visible_text(root, TranslationServer.translate("BATTLE_PICK_TARGET"))


func _battle_node(root: Node) -> Node:
	for node in root.find_children("*", "", true, false):
		if node.has_method("enemy_guard_up"):
			return node
	return null


func _crux_ready(root: Node) -> bool:
	return _choosing_command(root) and _battle_node(root).get("_party")[0].crux.is_full()


## Walka we dwóch aż do końca: w kwiecie wybiera TEAM_PLAYER, w wyborze celu przesuwa kursor na wskazany cel.
func _play_team(root: Node) -> void:
	var player: RefCounted = load("res://tools/team_player.gd").new()
	var target: Battler = null
	while _scene.get("in_battle"):
		if _choosing_command(root):
			var menu: Node = root.find_children("*", "", true, false).filter(_is_flower)[0]
			var plan: Dictionary = player.decide(_battle_node(root), menu)
			_log_duel(root)
			print("    -> ", menu.get("_member").display_name(), ": ", plan.why)
			target = plan.target
			for key: String in plan.keys:
				await _tap(key, 4)
		elif _visible_text(root, TranslationServer.translate("BATTLE_PICK_TARGET")):
			var picker: TargetPicker = _battle_node(root).get("_hud").get("_target_select").get("_picker")
			for i in 8:
				if target == null or picker.current() == target:
					break
				await _tap("move_right", 4)
			await _tap("ui_accept", 4)
		elif _waits_for_enter(root):
			await _tap("ui_accept")
		await _frames(10)
	print("TEAM koniec walki")


func _log_duel(root: Node) -> void:
	var battle := _battle_node(root)
	var line := ""
	for battler: Battler in battle.get("_party") + battle.get("_enemies"):
		line += "%s HP %d SP %d%s%s%s  " % [battler.display_name(), battler.hp, battler.sp,
				" szykuje" if battler.is_charging() else "", " przełamany" if battler.is_broken() else "",
				" pancerz" if battler.has_guard_up() else ""]
	print("  DUEL ", line)


## Które miejsce listy umiejętności wybrać, gdy menu czeka na komendę, a potwór ma cały pancerz: cios
## rozbijający pancerz, którego postać może użyć (-1 = nie teraz).
func _guard_breaker(root: Node) -> int:
	# Bez typu Battle: ten skrypt startuje przed autoloadami, a battle.gd używa DialogueService i Sound.
	var menu: Node = null
	var battle: Node = null
	for node in root.find_children("*", "", true, false):
		if _is_flower(node):
			menu = node
		elif node.has_method("enemy_guard_up"):
			battle = node
	if menu == null or battle == null or not menu.is_choosing_command() or not battle.call("enemy_guard_up"):
		return -1
	return menu.guard_breaker_index()


## Nagrywa ekran przez `ms` milisekund w tempie 60 klatek na sekundę (gra bez vsync liczy klatki szybciej,
## więc zapisujemy tylko klatki co ok. 16,7 ms czasu rzeczywistego).
func _film(out_dir: String, arg: String) -> void:
	var parts := arg.split(",")
	var duration := int(parts[1]) if parts.size() > 1 else 1000
	var start := Time.get_ticks_msec()
	var saved := 0
	while Time.get_ticks_msec() - start < duration:
		await process_frame
		if Time.get_ticks_msec() - start >= saved * 1000.0 / 60.0:
			RenderingServer.force_draw(false)
			root.get_texture().get_image().save_png(out_dir.path_join("%s_%03d.png" % [parts[0], saved]))
			saved += 1
	print("FILM %s: %d klatek" % [parts[0], saved])


## Kwiat komend walki; bez typu FlowerMenu, bo ten skrypt startuje przed autoloadami (Sound).
func _is_flower(node: Node) -> bool:
	return node.get_script() != null and (node.get_script() as Script).get_global_name() == &"FlowerMenu"


func _pad_button(button: int) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button as JoyButton
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame
		await process_frame


## Gałka jak prawdziwa: wiele drobnych zdarzeń na jedno wychylenie.
func _tilt(target: String) -> void:
	var tilt := Vector2(target.get_slice(",", 0).to_float(), target.get_slice(",", 1).to_float())
	for share: float in [0.2, 0.5, 0.7, 0.9, 1.0, 1.0, 0.6, 0.2, 0.0]:
		for axis: JoyAxis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
			var event := InputEventJoypadMotion.new()
			event.axis = axis
			event.axis_value = share * tilt[0 if axis == JOY_AXIS_LEFT_X else 1]
			Input.parse_input_event(event)
		await process_frame
