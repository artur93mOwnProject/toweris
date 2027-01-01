class_name WaterMask
extends RefCounted
## Maska wody mapy dla shadera living_water, liczona raz przez generator: R = woda, G = odległość od brzegu,
## B = odległość od brzegu powyżej (oba w pikselach × SCALE, najwyżej MAX_DISTANCE). Za krawędzią mapy woda płynie dalej.

const SCALE := 4
const MAX_DISTANCE := 63
const STRAIGHT := 5  ## wagi odległości: krok prosty i na ukos (przybliżenie 1 : 1,4)
const DIAGONAL := 7


## Maska z warstwy podłoża; `skip` = kratki, na których wodę rysuje coś innego (np. ujście wodospadu).
static func from_ground(ground: TileMapLayer, size: Vector2i, skip: Dictionary) -> Image:
	var size_px := size * Grid.TILE_SIZE
	var water := PackedByteArray()
	water.resize(size_px.x * size_px.y)
	var sheets := {}  # źródło -> obraz arkusza
	for cell in ground.get_used_cells():
		var id := ground.get_cell_source_id(cell)
		if skip.has(cell) or not Rect2i(Vector2i.ZERO, size).has_point(cell):
			continue
		if not sheets.has(id):
			var texture := (ground.tile_set.get_source(id) as TileSetAtlasSource).texture
			sheets[id] = Image.load_from_file(ProjectSettings.globalize_path(texture.resource_path))
		var from := ground.get_cell_atlas_coords(cell) * Grid.TILE_SIZE
		for y in Grid.TILE_SIZE:
			for x in Grid.TILE_SIZE:
				if is_water((sheets[id] as Image).get_pixel(from.x + x, from.y + y)):
					water[(cell.y * Grid.TILE_SIZE + y) * size_px.x + cell.x * Grid.TILE_SIZE + x] = 1
	return bake(water, size_px)


## Niebieskie piksele wody razem z jej jasnymi refleksami; biała piana przy brzegu to już brzeg.
static func is_water(color: Color) -> bool:
	return color.b > 0.6 and color.b > color.r + 0.15 and color.b > color.g + 0.01


## `water` = 1 bajt na piksel (rzędami), 1 = woda. Mniejsza `scale` sięga dalej od brzegu (1 = 255 px, otwarte morze);
## materiał musi mieć wtedy `mask_range` = 255 / scale.
static func bake(water: PackedByteArray, size_px: Vector2i, scale := SCALE) -> Image:
	var most := 255 / scale
	var shore := _shore_distance(water, size_px, most)
	var image := Image.create_empty(size_px.x, size_px.y, false, Image.FORMAT_RGB8)
	for x in size_px.x:
		var above := most
		for y in size_px.y:
			var i := y * size_px.x + x
			above = mini(above + 1, most) if water[i] else 0
			if water[i]:
				image.set_pixel(x, y, Color8(255, mini(shore[i] / STRAIGHT, most) * scale, above * scale))
	return image


## Odległość każdego piksela od lądu w dwóch przejściach (z góry i z dołu), w jednostkach STRAIGHT.
static func _shore_distance(water: PackedByteArray, size_px: Vector2i, most: int) -> PackedInt32Array:
	var w := size_px.x
	var far := (most + 1) * STRAIGHT
	var d := PackedInt32Array()
	d.resize(water.size())
	for i in water.size():
		d[i] = far if water[i] else 0
	for y in size_px.y:
		for x in w:
			var i := y * w + x
			if x > 0:
				d[i] = mini(d[i], d[i - 1] + STRAIGHT)
			if y > 0:
				d[i] = mini(d[i], d[i - w] + STRAIGHT)
				if x > 0:
					d[i] = mini(d[i], d[i - w - 1] + DIAGONAL)
				if x < w - 1:
					d[i] = mini(d[i], d[i - w + 1] + DIAGONAL)
	for y in range(size_px.y - 1, -1, -1):
		for x in range(w - 1, -1, -1):
			var i := y * w + x
			if x < w - 1:
				d[i] = mini(d[i], d[i + 1] + STRAIGHT)
			if y < size_px.y - 1:
				d[i] = mini(d[i], d[i + w] + STRAIGHT)
				if x < w - 1:
					d[i] = mini(d[i], d[i + w + 1] + DIAGONAL)
				if x > 0:
					d[i] = mini(d[i], d[i + w - 1] + DIAGONAL)
	return d
