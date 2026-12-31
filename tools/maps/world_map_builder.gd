class_name WorldMapBuilder
extends TerrainMapBuilder
## Mapa świata (miniatury jak w JRPG): duże obszary terenu z kafelków (TerrainMapBuilder), a miejsca to ikony
## (scenes/world/objects/world/).
## Świat kończy się morzem. Bohater jest mały (MINI_FRAMES), a kroki mogą zacząć losową walkę (RandomEncounters).


const WORLD_DIR := "res://scenes/world/objects/world/"
const MINI_FRAMES := "res://data/sprites/hero_mini_frames.tres"
const ENCOUNTERS_SCRIPT := "res://scripts/encounters/random_encounters.gd"
const VIEW_SCRIPT := "res://scripts/worldmap/landmark_view.gd"
const SIGN_SCRIPT := "res://scripts/worldmap/place_sign.gd"
const HUD_SCRIPT := "res://scripts/worldmap/world_hud.gd"
const FLOCK_SCRIPT := "res://scripts/worldmap/bird_flock.gd"
const SMOKE_SCRIPT := "res://scripts/worldmap/chimney_smoke.gd"
const LEAVES_SCENE := "res://scenes/world/ambience/crown_leaves.tscn"
const LEAVES_LIFT := 270  ## tyle pikseli nad stopą pnia zaczynają opadać liście (wysokość chmur)
const SMOKE_PHASE := 1.3  ## sekund między kominami
const ICON_SIZE := 2  ## ikona lasu i gór zajmuje 2×2 kratki

## Najniższa kratka ściany korzenia w kolumnie `x`, w rzędach `rows` (x = od, y = do); -1, gdy jej tam nie ma.
func root_foot(x: int, rows: Vector2i) -> int:
	return terrain_foot("root", x, rows)


## Ikona 2×2 z lewą dolną kratką w `cell`, jeśli kratki (z zapasem `margin`) są wolne.
func place_icon(scene_name: String, cell: Vector2i, margin := 0) -> bool:
	var area := Rect2i(cell + Vector2i.UP, Vector2i.ONE * ICON_SIZE).grow(margin)
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			if not is_free(Vector2i(x, y)):
				return false
	add_object(WORLD_DIR + scene_name + ".tscn", cell)
	return true


## Pojedyncze ikony rozrzucone po obszarze: na każde `step`×`step` kratek najwyżej jedna, z szansą `chance`.
func scatter_icons(scene_name: String, area: Rect2i, step: int, chance: float, margin := 0) -> void:
	for y in range(area.position.y, area.end.y, step):
		for x in range(area.position.x, area.end.x, step):
			var cell := Vector2i(x + rng.randi() % step, y + rng.randi() % step)
			if rng.randf() < chance:
				place_icon(scene_name, cell, margin)


## Niewidoczna przeszkoda pod czymś, co jest tylko na obrazie terenu; `source` = teren (góry).
func block_cell(cell: Vector2i, source: int) -> void:
	obstacles.set_cell(cell, source, Vector2i.ZERO)
	_blocked[cell] = true
	_solid[cell] = true


## Nazwa miejsca nad wejściem w `cell`, widoczna z bliska (PlaceSign); `lift` = ile pikseli nad kratką.
func add_place_sign(place_key: String, cell: Vector2i, lift: int) -> void:
	var sign := Node2D.new()
	sign.name = "Sign" + place_key.to_pascal_case()
	sign.set_script(load(SIGN_SCRIPT))
	sign.set("place_key", place_key)
	sign.set("lift", lift)
	sign.position = Grid.to_position(cell)
	root.add_child(sign)
	sign.owner = root


func add_encounters(table_path: String) -> void:
	var node := Node.new()
	node.name = "RandomEncounters"
	node.set_script(load(ENCOUNTERS_SCRIPT))
	node.set("table", load(table_path))
	root.add_child(node)
	node.owner = root


## Minimapa i skróty na ekranie (WorldHud) oraz kamera, która unosi się przy drzewie (LandmarkView);
## `landmark` = kratka Hanataki.
func add_world_hud(landmark: Vector2i) -> void:
	var hud := CanvasLayer.new()
	hud.name = "WorldHud"
	hud.set_script(load(HUD_SCRIPT))
	hud.set("landmark", landmark)
	root.add_child(hud)
	hud.owner = root
	var view := Node.new()
	view.name = "LandmarkView"
	view.set_script(load(VIEW_SCRIPT))
	view.set("landmark", landmark)
	root.add_child(view)
	view.owner = root


## Życie na mapie: ptaki w kadrze, dym z kominów `chimneys` (piksele mapy) i liście z korony nad `landmark`.
func add_life(landmark: Vector2i, chimneys: Array) -> void:
	_add_scripted("BirdFlock", FLOCK_SCRIPT, Vector2.ZERO)
	for i in chimneys.size():
		_add_scripted("Smoke%d" % (i + 1), SMOKE_SCRIPT, chimneys[i]).set("phase", i * SMOKE_PHASE)
	var leaves: Node2D = (load(LEAVES_SCENE) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	leaves.position = Grid.to_position(landmark) + Vector2.UP * LEAVES_LIFT
	root.add_child(leaves)
	leaves.owner = root


func _add_scripted(node_name: String, script: String, at: Vector2) -> Node2D:
	var node := Node2D.new()
	node.name = node_name
	node.set_script(load(script))
	node.position = at
	root.add_child(node)
	node.owner = root
	return node


## Mały bohater mapy świata; `offset` stawia jego stopy na kratce.
func add_mini_hero(cell: Vector2i, offset: Vector2, shadow: Vector2i) -> void:
	add_hero(cell)
	var hero: Node = root.get_node("Hero")
	hero.set("map_frames", load(MINI_FRAMES))
	hero.set("map_offset", offset)
	hero.set("map_shadow", shadow)
