extends IsoNode
## Poste de madera a un lado de un vano de puerta.

var r: Rect2


func setup(rect: Rect2) -> void:
	r = rect
	position = Iso.proj(r.end.x, r.end.y) + Vector2(0, 0.5)  # justo delante de la pared


func _draw() -> void:
	iso_box(r, Iso.WALL_H + 5, Pal.FRAME, Iso.shade(Pal.FRAME, 0.75), Iso.shade(Pal.FRAME, 1.25))
