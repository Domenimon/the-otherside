extends IsoNode
## Partículas (chispas del ataque, vapor de la olla) y el arco cian del swing.


func _physics_process(dt: float) -> void:
	var ps := Game.particles
	for i in range(ps.size() - 1, -1, -1):
		var p := ps[i]
		p.life -= dt
		if p.life <= 0.0:
			ps.remove_at(i)
			continue
		p.p += p.v * dt
		p.z += p.vz * dt
		if p.type == "spark":
			p.v *= (1.0 - 3.0 * dt)
	queue_redraw()


func _draw() -> void:
	for p in Game.particles:
		var a := clampf(p.life / p.max, 0.0, 1.0)
		var q := P(p.p.x, p.p.y, p.z)
		var s: float = p.size
		if p.type == "steam":
			draw_circle(q, s * (1.6 - a * 0.6), Iso.alpha(p.color, a * 0.5))
		else:
			draw_rect(Rect2(q - Vector2(s, s) * 0.5, Vector2(s, s)), Iso.alpha(p.color, a))
	_draw_attack_arc()


func _draw_attack_arc() -> void:
	var d := Game.dawn
	if d == null or d.attack_t <= 0.0:
		return
	var prog: float = 1.0 - d.attack_t / d.ATTACK_T
	var alpha := 1.0 - prog
	var radius := 20.0 + prog * 8.0
	# arco de 120° en el plano del piso, proyectado a iso
	var pts := PackedVector2Array()
	for i in 17:
		var a: float = d.attack_dir - PI / 3.0 + (TAU / 3.0) * (i / 16.0)
		pts.append(P(d.wpos.x + cos(a) * radius, d.wpos.y + sin(a) * radius, 8))
	var outer := Iso.alpha(Pal.CYAN, alpha * 0.85)
	draw_polyline(pts, outer, 8.0)
	draw_circle(pts[0], 4.0, outer)
	draw_circle(pts[pts.size() - 1], 4.0, outer)
	draw_polyline(pts, Iso.alpha(Pal.WHITE, alpha * 0.8), 2.5)
