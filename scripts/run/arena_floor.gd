extends IsoNode
## Piso del Reino: damero índigo con una roseta de hilo cian al centro y
## borde luminoso. Estático: se dibuja una vez.


func _draw() -> void:
	var r := Arena.R
	var n := int(r.size.x / Arena.TILE)
	for i in n:
		for j in n:
			var t := Rect2(r.position.x + i * Arena.TILE, r.position.y + j * Arena.TILE, Arena.TILE, Arena.TILE)
			fill(proj_rect(t), Arena.FLOOR_A if (i + j) % 2 == 0 else Arena.FLOOR_B)
	# roseta: anillos concéntricos + 8 radios (el patrón perfecto que Dawn sigue)
	var c := Arena.C
	for rad in [36.0, 72.0, 108.0]:
		_ring(c, rad, Iso.alpha(Arena.THREAD, 0.22))
	for k in 8:
		var a := TAU * k / 8.0
		draw_line(P(c.x + cos(a) * 36, c.y + sin(a) * 36), P(c.x + cos(a) * 108, c.y + sin(a) * 108),
			Iso.alpha(Arena.THREAD, 0.16), 1.0)
	for k in 8:
		var a := TAU * k / 8.0 + PI / 8.0
		var q := Vector2(c.x + cos(a) * 72, c.y + sin(a) * 72)
		_ring(q, 10.0, Iso.alpha(Arena.THREAD, 0.18))
	# borde del cuarto: hilo brillante
	var edge := proj_rect(r)
	edge.append(edge[0])
	draw_polyline(edge, Iso.alpha(Arena.THREAD, 0.55), 2.0)
	# labio frontal (bordes sur y este), bajito para no tapar a nadie
	var lip := Vector2(0, 5)
	quad(P(r.position.x, r.end.y), P(r.end.x, r.end.y), P(r.end.x, r.end.y) + lip, P(r.position.x, r.end.y) + lip, Arena.RIM_L)
	quad(P(r.end.x, r.position.y), P(r.end.x, r.end.y), P(r.end.x, r.end.y) + lip, P(r.end.x, r.position.y) + lip, Arena.RIM_R)


## Círculo en el plano del piso, proyectado.
func _ring(c: Vector2, rad: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 49:
		var a := TAU * i / 48.0
		pts.append(P(c.x + cos(a) * rad, c.y + sin(a) * rad))
	draw_polyline(pts, col, 1.0)
