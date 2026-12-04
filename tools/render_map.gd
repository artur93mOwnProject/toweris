extends SceneTree
## Zapisuje całą mapę jako jeden obraz PNG (do przeglądu z projektantem), bez kamery bohatera.
## Z --collisions rysuje na wierzchu mapę kolizji (CollisionOverlay): czerwone = zablokowane,
## niebieskie = przejścia, żółte = dziury w brzegu (wypisuje je też w konsoli). Powiększenie --scale=2 (piksele bez wygładzania).
##
## Uruchomienie (z oknem, bo obraz wymaga renderowania):
##   godot --path . --script res://tools/render_map.gd -- <scena.tscn> <wynik.png> [--collisions] [--scale=2]

const SETTLE_FRAMES := 10  # klatki na _ready obiektów i pierwsze rysowanie
## Ładowana w czasie działania: skrypt --script kompiluje się przed autoloadami (Game), a nakładka zależy od MapExit.
const OVERLAY_SCRIPT := "res://tools/maps/collision_overlay.gd"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		push_error("Użycie: -- <scena.tscn> <wynik.png> [--collisions] [--scale=2]")
		quit(1)
		return
	var map: Node = (load(args[0]) as PackedScene).instantiate()
	var ground: TileMapLayer = map.get_node("Ground")
	var used := ground.get_used_rect()
	var viewport := SubViewport.new()
	viewport.size = used.end * Grid.TILE_SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(viewport)
	var camera := map.get_node_or_null("Hero/Camera") as Camera2D
	if camera:
		camera.enabled = false
	viewport.add_child(map)
	for i in SETTLE_FRAMES:
		await process_frame
	if "--collisions" in args:
		var overlay: Node2D = load(OVERLAY_SCRIPT).new()
		overlay.z_index = RenderingServer.CANVAS_ITEM_Z_MAX
		viewport.add_child(overlay)
		overlay.call("read_map", map)
		await process_frame
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	var scale := _scale_arg(args)
	if scale > 1:
		image.resize(image.get_width() * scale, image.get_height() * scale, Image.INTERPOLATE_NEAREST)
	image.save_png(args[1])
	print("Zapisano ", args[1])
	quit()


func _scale_arg(args: PackedStringArray) -> int:
	for arg in args:
		if arg.begins_with("--scale="):
			return maxi(1, int(arg.trim_prefix("--scale=")))
	return 1
