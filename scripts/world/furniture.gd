extends IsoNode
## Mueble como prisma iso + detalle por tipo dibujado sobre la tapa.

var r: Rect2
var z := 0.0
var type := ""

const BASE := {
	"bedDawn": "#7a5230", "bedParents": "#7a5230", "bedQuilt": "#7a5230",
	"shelf": "#8a5a32", "counter": "#8a5a32", "table": "#8a5a32", "teaTable": "#8a5a32",
	"radio": "#8a5a32", "chair": "#8a5a32", "toybox": "#8a5a32",
	"armchair": "#a8845c", "sofa": "#a8845c",
	"fridge": "#c9c9cf", "stove": "#7a7a86", "yarnBasket": "#a8783f", "lamp": "#6e4526",
	"dresser": "#4a4064", "cabinet": "#9a6432", "bookshelf": "#8a5a32",
	"rockinghorse": "#a5673f", "coffeeTable": "#8a5a32",
}


func setup(d: Dictionary) -> void:
	r = d.r
	z = d.z
	type = d.type
	position = Iso.proj(r.end.x, r.end.y)


func top_rect(ox: float, oy: float, w: float, h: float, col: Color) -> void:
	fill(proj_rect(Rect2(r.position.x + ox, r.position.y + oy, w, h), z), col)


func top_dot(ox: float, oy: float, rad: float, col: Color) -> void:
	ellipse(P(r.position.x + ox, r.position.y + oy, z), rad * 1.3, rad * 0.75, col)


func _draw() -> void:
	var base := Color(BASE.get(type, "#8a6a42"))
	iso_box(r, z, Iso.shade(base, 0.82), Iso.shade(base, 0.62), Iso.shade(base, 1.05))
	var w := r.size.x
	var h := r.size.y
	match type:
		"bedDawn":
			top_rect(3, 3, w - 6, h - 6, Color("#49c8ba"))
			top_rect(5, 5, 20, 14, Pal.WHITE)             # almohada
			top_rect(3, h - 20, w - 6, 5, Pal.PONCHO_HEM)  # franja
		"bedParents":
			top_rect(3, 3, w - 6, h - 6, Color("#5a678c"))
			top_rect(5, 5, 18, 13, Color("#cfc4ff"))
			top_rect(w - 23, 5, 18, 13, Color("#cfc4ff"))
		"bedQuilt":
			var qc := [Color("#e57a90"), Color("#ffce7a"), Color("#f4e9d8"), Color("#d98a5f")]
			var i := 0
			var qy := 4.0
			while qy < h - 12:
				var qx := 4.0
				while qx < w - 12:
					top_rect(qx, qy, 13, 12, qc[i % 4])
					i += 1
					qx += 14
				qy += 13
			top_rect(5, 4, 18, 11, Pal.WHITE)
		"shelf":
			top_dot(14, 7, 4, Pal.GOLD)
			top_dot(34, 7, 4, Pal.CYAN)
			top_dot(54, 7, 4, Pal.MAGENTA)
			top_dot(74, 7, 4, Color("#9d8cff"))
			top_dot(94, 7, 4, Color("#7fd05a"))
		"toybox":
			top_rect(4, 4, w - 8, h - 8, Color("#9d8cff"))
		"armchair":
			top_rect(4, 6, w - 8, h - 10, Color("#c5a075"))
			top_rect(4, 2, w - 8, 6, Color("#8a6a48"))
		"sofa":
			top_rect(4, 6, w - 8, h - 10, Color("#c5a075"))
		"yarnBasket":
			top_dot(8, 9, 5, Pal.CYAN)
			top_dot(17, 11, 4, Color("#35b8ac"))
		"lamp":
			var p := P(r.position.x + w / 2, r.position.y + h / 2, z)
			quad(p + Vector2(-9, 2), p + Vector2(9, 2), p + Vector2(5, -8), p + Vector2(-5, -8), Pal.GOLD)
		"stove":
			top_dot(14, 14, 5, Color("#3a3a44"))
			top_dot(36, 13, 8, Color("#2b2b33"))  # la olla de Rose
			top_dot(36, 12, 6.5, Color("#44444e"))
		"counter":
			top_rect(3, 3, w - 6, h - 6, Color("#c9a26a"))
			top_dot(16, 11, 3, Color("#e57a90"))
			top_dot(28, 11, 3, Color("#ffce7a"))
		"fridge":
			top_rect(3, 3, w - 6, h - 6, Color("#dcdce2"))
		"radio":
			top_rect(3, 3, w - 6, h - 6, Color("#4a3020"))
			top_dot(8, 9, 2, Pal.GOLD)
		"dresser":
			top_rect(3, 3, w - 6, h - 6, Color("#5a527a"))
		"table":
			top_rect(3, 3, w - 6, h - 6, Color("#9a6a3c"))
			top_dot(28, 22, 7, Pal.WHITE)  # dos platos
			top_dot(76, 22, 7, Pal.WHITE)
			top_dot(28, 22, 4, Color("#d9d2c4"))
			top_dot(76, 22, 4, Color("#d9d2c4"))
		"teaTable":
			top_dot(13, 10, 4, Color("#f4e9d8"))  # taza de té
			top_dot(13, 9, 2.5, Color("#b07a4a"))
		"cabinet":
			# frascos alineados sobre el gabinete
			top_dot(14, 10, 3, Color("#e8a03a"))
			top_dot(26, 10, 3, Color("#c97c3a"))
			top_dot(38, 10, 3, Color("#e8c064"))
			top_dot(50, 10, 3, Color("#a04432"))
		"bookshelf":
			var bc := [Color("#e0577f"), Color("#3fb8ac"), Color("#e8a03a"), Color("#7fd05a"), Color("#9d8cff")]
			for i in 5:
				top_rect(3, 6 + i * 13, w - 6, 9, bc[i])
		"rockinghorse":
			# caballito de madera (futuro arma-montura)
			var p := P(r.position.x + w / 2, r.position.y + h / 2, z)
			draw_circle(p + Vector2(7, -6), 4, Color("#8a5230"))
			draw_rect(Rect2(p.x + 5, p.y - 4, 4, 6), Color("#8a5230"))
			draw_rect(Rect2(p.x + 4, p.y - 11, 2, 4), Color("#5e3418"))
		"coffeeTable":
			# juegos de mesa apilados
			top_rect(6, 4, 14, 9, Color("#3fb8ac"))
			top_rect(8, 2, 14, 9, Color("#e0577f"))
			top_rect(24, 6, 12, 8, Color("#e8a03a"))
