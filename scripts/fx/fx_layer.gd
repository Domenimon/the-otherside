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
	if d == null or d.atk_kind == "":
		return
	var a: Dictionary = Game.weapon.attack(d.atk_kind)
	var col: Color = a.color
	if d.atk_phase == "windup":
		if a.shape == "arc":
			# aviso para la jugadora: dónde va a caer el heavy
			var k: float = 1.0 - d.atk_t / a.windup
			_arc(d, a.range, a.arc, Iso.alpha(col, 0.12 + 0.25 * k), 2.0)
		return
	var prog: float = d.atk_progress()
	var alpha := 1.0 - prog
	if a.shape == "ring":
		var rad: float = a.range * prog
		var pts := PackedVector2Array()
		for i in 41:
			var ang := TAU * i / 40.0
			pts.append(P(d.wpos.x + cos(ang) * rad, d.wpos.y + sin(ang) * rad, 2))
		draw_polyline(pts, Iso.alpha(col, alpha * 0.8), 6.0)
		draw_polyline(pts, Iso.alpha(Pal.WHITE, alpha * 0.7), 2.0)
		return
	var radius: float = a.range * (0.66 + prog * 0.27)
	var w := 8.0 if d.atk_kind == "light" else 12.0
	_arc(d, radius, a.arc, Iso.alpha(col, alpha * 0.85), w)
	_arc(d, radius, a.arc, Iso.alpha(Pal.WHITE, alpha * 0.8), w * 0.3)


## Abanico de medio ángulo `half` en el plano del piso, proyectado a iso.
func _arc(d, radius: float, half: float, col: Color, w: float) -> void:
	var pts := PackedVector2Array()
	for i in 17:
		var ang: float = d.attack_dir - half + 2.0 * half * (i / 16.0)
		pts.append(P(d.wpos.x + cos(ang) * radius, d.wpos.y + sin(ang) * radius, 8))
	draw_polyline(pts, col, w)
	draw_circle(pts[0], w * 0.5, col)
	draw_circle(pts[pts.size() - 1], w * 0.5, col)
