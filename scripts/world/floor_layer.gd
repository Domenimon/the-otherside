extends IsoNode
## Capa plana bajo todo lo demás: jardín, pisos, vanos, tapetes y juguetes.
## Es estática: se dibuja una sola vez.


func _draw() -> void:
	_draw_garden()
	for key in HouseData.ROOMS:
		var room: Dictionary = HouseData.ROOMS[key]
		_draw_floor(room.r, room.floor, room.wood)
	for d in HouseData.DOORS:
		fill(proj_rect(d.r), d.floor)
	_draw_rugs()
	_draw_toys()


func _draw_floor(r: Rect2, col: Color, wood: bool) -> void:
	fill(proj_rect(r), col)
	if wood:
		# tablones de madera (líneas a lo largo de x de mundo)
		var lc := Color(0.353, 0.176, 0.059, 0.25)
		var y := r.position.y + 14
		while y < r.end.y:
			draw_line(P(r.position.x, y), P(r.end.x, y), lc, 1.0)
			y += 14
	else:
		var lc := Color(0, 0, 0, 0.06)
		var y := r.position.y + 24
		while y < r.end.y:
			draw_line(P(r.position.x, y), P(r.end.x, y), lc, 1.0)
			y += 24
		var x := r.position.x + 24
		while x < r.end.x:
			draw_line(P(x, r.position.y), P(x, r.end.y), lc, 1.0)
			x += 24


func _draw_garden() -> void:
	# jardín de rosas de Rose, floreciente (Acto 1) — exterior inferior izquierdo
	fill(proj_rect(Rect2(40, 400, 168, 110)), Color("#1d3524"))
	fill(proj_rect(Rect2(96, 400, 30, 110)), Color("#5a5a66"))  # caminito
	for b in [Vector2(64, 420), Vector2(64, 470), Vector2(150, 430), Vector2(160, 480), Vector2(140, 500), Vector2(70, 500)]:
		var p := P(b.x, b.y)
		ellipse(p + Vector2(0, -4), 13, 9, Color("#2a5232"))
		ellipse(p + Vector2(8, 0), 9, 7, Color("#2a5232"))
		var rose := Color("#e0577f")
		for o in [Vector2(-5, -9), Vector2(4, -6), Vector2(-1, -2), Vector2(9, -2)]:
			draw_rect(Rect2(p + o, Vector2(3, 3)), rose)


func _draw_rugs() -> void:
	for rug in HouseData.RUGS:
		if rug.type == "ellipse":
			var p := P(rug.c.x, rug.c.y)
			ellipse(p, rug.rx, rug.ry, rug.color)
			var ring := Iso.ellipse_pts(p, rug.rx * 0.72, rug.ry * 0.72)
			ring.append(ring[0])
			draw_polyline(ring, rug.ring, 1.5)
		else:
			var r: Rect2 = rug.r
			fill(proj_rect(r), rug.color)
			var pts := proj_rect(r.grow(-8))
			pts.append(pts[0])
			draw_polyline(pts, Color(0, 0, 0, 0.18), 1.5)


func _draw_toys() -> void:
	# filas perfectamente rectas — nunca romper la alineación
	for t in HouseData.toys():
		var c: Color = t.color
		iso_box(Rect2(t.x, t.y, 9, 9), 5, Iso.shade(c, 0.75), Iso.shade(c, 0.55), c)
	# la pelota de playa, lo único fuera de las filas (como en el render)
	var b := P(366, 120)
	draw_circle(b + Vector2(0, -5), 6, Color("#e8453a"))
	draw_circle(b + Vector2(-2, -6.5), 3, Color("#f4f1ff"))
	draw_circle(b + Vector2(2.5, -3.5), 2.5, Color("#3fb8e0"))
