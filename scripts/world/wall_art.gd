extends IsoNode
## Billboard sobre la cara sur de una pared norte (dibujos, ventana, fotos, cuadro).

var ax := 0.0
var ay := 0.0
var type := ""


func setup(d: Dictionary) -> void:
	ax = d.x
	ay = d.y
	type = d.type
	position = Vector2(0, (ax + 81.0) * 0.5)  # profundidad del prototipo JS


func _draw() -> void:
	var p := P(ax, ay)
	var top := p.y - Iso.WALL_H
	match type:
		"drawing":
			# arte infantil de Dawn: hojita blanca con garabatos
			draw_rect(Rect2(p.x - 5, top + 6, 10, 12), Color("#f7f2e2"))
			var cs := [Color("#e0577f"), Color("#3fb8ac"), Color("#e8a03a"), Color("#7fd05a")]
			var k := int(ax * 7) % 4
			draw_rect(Rect2(p.x - 3, top + 9, 6, 3), cs[k])
			draw_rect(Rect2(p.x - 2, top + 13, 4, 2), cs[(k + 1) % 4])
		"window":
			# ventana nocturna con cortinas cian (living)
			draw_rect(Rect2(p.x - 17, top + 3, 34, 20), Color("#5e3418"))
			draw_rect(Rect2(p.x - 14, top + 5, 28, 16), Color("#1c2a4a"))
			draw_rect(Rect2(p.x - 11, top + 7, 2, 2), Color(0.81, 0.77, 1.0, 0.5))
			draw_rect(Rect2(p.x - 17, top + 3, 5, 21), Color("#7fd8d0"))
			draw_rect(Rect2(p.x + 12, top + 3, 5, 21), Color("#7fd8d0"))
		"photo":
			draw_rect(Rect2(p.x - 4, top + 6, 8, 10), Color("#5e3418"))
			draw_rect(Rect2(p.x - 2.5, top + 8, 5, 6), Color("#e8cfa0"))
			draw_rect(Rect2(p.x - 1.5, top + 9.5, 3, 3), Color("#8a5a3a"))
		"painting":
			draw_rect(Rect2(p.x - 9, top + 5, 18, 13), Color("#5e3418"))
			draw_rect(Rect2(p.x - 7, top + 7, 14, 9), Color("#9ab86a"))
			draw_rect(Rect2(p.x - 7, top + 7, 14, 4), Color("#c9e0f4"))
