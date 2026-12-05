extends IsoNode
## Bloque con altura del Reino: pilar o tramo del borde trasero.
## Prisma iso con hilos cian enrollados (el tejido de la Guardiana).

var r: Rect2
var z := 0.0
var pillar := false


func setup(rect: Rect2, height: float, is_pillar: bool) -> void:
	r = rect
	z = height
	pillar = is_pillar
	position = Iso.proj(r.end.x, r.end.y)


func _process(_dt: float) -> void:
	if pillar:
		queue_redraw()


func _draw() -> void:
	iso_box(r, z, Arena.RIM_L, Arena.RIM_R, Arena.RIM_TOP)
	if not pillar:
		return
	# anillos de hilo que respiran
	for k in 3:
		var h := 10.0 + k * 12.0 + sin(Game.time * 1.6 + k) * 1.5
		var pts := PackedVector2Array([
			P(r.position.x, r.end.y, h), P(r.end.x, r.end.y, h), P(r.end.x, r.position.y, h)])
		draw_polyline(pts, Iso.alpha(Arena.THREAD, 0.35 + 0.15 * sin(Game.time * 2.0 + k)), 1.5)
	# remate: rombo de luz en la tapa
	var top := P(r.position.x + r.size.x * 0.5, r.position.y + r.size.y * 0.5, z)
	quad(top + Vector2(0, -4), top + Vector2(6, 0), top + Vector2(0, 4), top + Vector2(-6, 0),
		Iso.alpha(Arena.THREAD, 0.6))
