class_name ScreenRendering
extends RefCounted
## Sposób rysowania ekranu. Gra domyślnie rysuje pixel art: mała rozdzielczość (480×270) powiększana
## całkowicie i obiekty przyciągane do pełnych pikseli. Malowane obrazy z powolnym ruchem kamery (intro)
## wyglądają wtedy, jakby drżały, bo przesuwają się skokami o cały gruby piksel; dla nich włączamy
## rysowanie gładkie w pełnej rozdzielczości okna.


## smooth = true: gładko w rozdzielczości okna; false: pixel art jak w ustawieniach projektu.
static func set_smooth(window: Window, smooth: bool) -> void:
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if smooth else Window.CONTENT_SCALE_MODE_VIEWPORT
	RenderingServer.viewport_set_snap_2d_transforms_to_pixel(window.get_viewport_rid(), not smooth)
