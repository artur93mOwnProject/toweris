class_name WorldChart
extends RefCounted
## Dane minimapy świata (bez węzłów HUD): teren każdej kratki, krainy odkryte przez gracza i gotowe obrazy.
## Kraina to wszystko, co da się obejść, nie przechodząc przez morze ani korzeń; ląd za korzeniem to inna kraina.

enum Terrain { PATH, SEA, ROOT, FOREST, CLIFF, SNOW, WASTE, GRASS }

const GRASS_TILE := Vector2i(0, 3)  ## kafelek samej trawy w zestawie drogi (źródło 0)
const COLORS: Dictionary[Terrain, Color] = {
	Terrain.PATH: Color("e0aa62"), Terrain.SEA: Color("2f7fd6"), Terrain.ROOT: Color("7a4a2a"),
	Terrain.FOREST: Color("1f6b2f"), Terrain.CLIFF: Color("8d8f88"), Terrain.SNOW: Color("eef4fb"),
	Terrain.WASTE: Color("cf8a4f"), Terrain.GRASS: Color("7ab33e"),
}
const CLOUD_LIGHT := Color("f3f7fc")
const CLOUD_SHADE := Color("d3e1f0")
const CLOUD_FREQUENCY := 0.11
const REVEAL := 5  ## odkryta kraina pokazuje też tyle kratek za brzegiem (morze, korzenie)
const LANDMARK_REVEAL := 15.0  ## Hanatakę widać zewsząd
const LANDMARK_CENTER := Vector2i(0, -8)  ## środek widocznego koła: połowa pnia nad jego kratką
const MINI_STEP := 2  ## piksel minimapy to tyle kratek
## Co wygrywa, gdy w pikselu minimapy jest kilka terenów (reszta: ten z lewego górnego rogu).
const LOUD: Array[Terrain] = [Terrain.ROOT, Terrain.PATH, Terrain.SEA]

var size := Vector2i.ZERO

var _terrain := {}  # kratka -> Terrain
var _seen := {}  # odkryte kratki


## `terrain`: kratka -> Terrain dla każdej kratki mapy `map_size`.
func _init(terrain: Dictionary, map_size: Vector2i) -> void:
	_terrain = terrain
	size = map_size


## Odczytuje teren z warstw mapy świata: numer źródła kafelka = Terrain.
static func from_layers(ground: TileMapLayer, obstacles: TileMapLayer) -> WorldChart:
	var terrain := {}
	var area := ground.get_used_rect()
	for y in area.size.y:
		for x in area.size.x:
			var c := Vector2i(x, y)
			var source := obstacles.get_cell_source_id(c)
			if source == -1:
				source = ground.get_cell_source_id(c)
				if source == Terrain.SEA:  # woda, po której da się przejść, to most
					source = Terrain.PATH
			terrain[c] = Terrain.GRASS if source == 0 and ground.get_cell_atlas_coords(c) == GRASS_TILE else source
	return WorldChart.new(terrain, area.size)


## Odkrywa krainę, w której leży `cell`.
func discover(cell: Vector2i) -> void:
	if _seen.has(cell):
		return
	var queue: Array[Vector2i] = [cell]
	var region := {cell: true}
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := c + step
			if _is_land(next) and not region.has(next):
				region[next] = true
				queue.append(next)
	_seen.merge(region)


func is_discovered(cell: Vector2i) -> bool:
	return _seen.has(cell)


## Chmury nad nieodkrytymi krainami (1 piksel = 1 kratka, przezroczyste tam, gdzie widać mapę);
## wokół `landmark` zawsze widać.
func cloud_cover(landmark: Vector2i) -> Image:
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var noise := FastNoiseLite.new()
	noise.frequency = CLOUD_FREQUENCY
	for y in size.y:
		for x in size.x:
			image.set_pixel(x, y, CLOUD_LIGHT if noise.get_noise_2d(x, y * 2) > 0.0 else CLOUD_SHADE)
	for c: Vector2i in _seen:
		image.fill_rect(Rect2i(c - Vector2i.ONE * REVEAL, Vector2i.ONE * (REVEAL * 2 + 1)), Color.TRANSPARENT)
	for y in size.y:
		for x in size.x:
			if Vector2(x, y).distance_to(landmark + LANDMARK_CENTER) <= LANDMARK_REVEAL:
				image.set_pixel(x, y, Color.TRANSPARENT)
	return image


## Obraz minimapy: teren w pomniejszeniu MINI_STEP, przykryty chmurami `cover`.
func mini_image(cover: Image) -> Image:
	var mini := size / MINI_STEP
	var image := Image.create_empty(mini.x, mini.y, false, Image.FORMAT_RGBA8)
	for y in mini.y:
		for x in mini.x:
			var corner := Vector2i(x, y) * MINI_STEP
			var cloud := cover.get_pixelv(corner)
			image.set_pixel(x, y, cloud if cloud.a > 0.0 else COLORS[_loudest(corner)])
	return image


## Piksel minimapy, w którym leży kratka.
static func mini_point(cell: Vector2i) -> Vector2i:
	return cell / MINI_STEP


func _is_land(cell: Vector2i) -> bool:
	return _terrain.has(cell) and not _terrain[cell] in [Terrain.SEA, Terrain.ROOT]


func _loudest(corner: Vector2i) -> Terrain:
	for terrain in LOUD:
		for y in MINI_STEP:
			for x in MINI_STEP:
				if _terrain[corner + Vector2i(x, y)] == terrain:
					return terrain
	return _terrain[corner]
