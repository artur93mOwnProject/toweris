class_name DropShadow
extends Node2D
## Miękki cień pod postacią lub obiektem: półprzezroczysta elipsa w pikselach. Węzeł stawiamy jako
## pierwsze dziecko (pod sprite'em), na wysokości stóp. Jeden wygląd cienia dla całej gry.

const COLOR := Color(0.067, 0.141, 0.118, 0.4)  ## ciemna zieleń z palety (#11241e), półprzezroczysta

@export var size := Vector2i(18, 6):  ## szerokość × wysokość w pikselach
	set(value):
		size = value
		queue_redraw()


func _draw() -> void:
	for row in PixelEllipse.rows(size):
		draw_rect(row, COLOR)
