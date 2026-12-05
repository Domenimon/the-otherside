extends IsoNode
## Puerta de salida de un cuarto: muestra su recompensa y, adentro, el color del
## bioma al que lleva. Dawn camina hacia la que quiere; cruzarla aplica la
## recompensa y pasa al siguiente cuarto.

var wpos := Vector2.ZERO
var reward := {}
var biome := 0
var grow := 0.0
var near := 0.0     # 0..1 qué tan cerca está Dawn (resalta la puerta)


func setup(at: Vector2, r: Dictionary, next_biome: int) -> void:
	wpos = at
	reward = r
	biome = next_biome
	position = Iso.proj(wpos.x, wpos.y)
	add_to_group("doors")


func ready_to_touch() -> bool:
	return grow >= 1.0


func _process(dt: float) -> void:
	grow = minf(1.0, grow + dt * 1.4)
	var d = Game.dawn
	var target := 0.0
	if d != null and is_instance_valid(d):
		target = clampf(1.0 - (d.wpos.distance_to(wpos) - 20.0) / 70.0, 0.0, 1.0)
	near = lerpf(near, target, 1.0 - exp(-8.0 * dt))
	queue_redraw()


func _draw() -> void:
	var g := ease(grow, 0.4)
	var pulse := 0.5 + 0.5 * sin(Game.time * 2.4 + wpos.x)
	var rc: Color = reward.color
	var inner := Arena.biome_color(biome)
	var w := 26.0 * g
	var h := 50.0 * g
	ellipse(Vector2(0, 2), 26 * g, 11 * g, Iso.alpha(rc, 0.12 + 0.1 * pulse + 0.15 * near))
	# marco con remate en arco
	var frame := Color("#171233")
	draw_rect(Rect2(-w / 2 - 3, -h, w + 6, h + 2), frame)
	draw_circle(Vector2(0, -h), w / 2 + 3, frame)
	# adentro: un vistazo del bioma siguiente
	draw_rect(Rect2(-w / 2, -h, w, h), Iso.alpha(Iso.shade(inner, 0.45), 0.95))
	draw_circle(Vector2(0, -h), w / 2, Iso.alpha(Iso.shade(inner, 0.45), 0.95))
	for k in 3:
		var y := -h * (0.2 + 0.25 * k) + sin(Game.time * 1.5 + k) * 2.0
		draw_line(Vector2(-w / 2 + 3, y), Vector2(w / 2 - 3, y), Iso.alpha(inner, 0.35 + 0.2 * pulse), 1.0)
	# borde del color de la recompensa
	var edge := Iso.alpha(rc, 0.6 + 0.4 * maxf(pulse * 0.5, near))
	draw_rect(Rect2(-w / 2, -h, w, h), edge, false, 1.5)
	draw_arc(Vector2(0, -h), w / 2, PI, TAU, 16, edge, 1.5)
	if g < 1.0:
		return
	# ícono flotante + texto de la recompensa
	var ic := Vector2(0, -h - w / 2 - 16 + sin(Game.time * 2.0 + wpos.y) * 2.0)
	draw_circle(ic, 9.0 + 2.0 * near, Iso.alpha(frame, 0.9))
	draw_circle(ic, 8.0 + 2.0 * near, Iso.alpha(rc, 0.25))
	_icon(ic, rc)
	var font := ThemeDB.fallback_font
	var a := 0.55 + 0.45 * near
	draw_string(font, ic + Vector2(-60, -14), reward.label, HORIZONTAL_ALIGNMENT_CENTER, 120, 8, Iso.alpha(rc, a))
	draw_string(font, ic + Vector2(-60, 24 + h + w / 2), reward.text, HORIZONTAL_ALIGNMENT_CENTER, 120, 8,
		Iso.alpha(Pal.WHITE, a))


## Glifo por tipo de recompensa (placeholder hasta tener íconos reales).
func _icon(c: Vector2, col: Color) -> void:
	match reward.type:
		"currency":
			quad(c + Vector2(0, -5), c + Vector2(4, 0), c + Vector2(0, 5), c + Vector2(-4, 0), col)
		"buff":
			tri(c + Vector2(0, -5), c + Vector2(5, 1), c + Vector2(-5, 1), col)
			draw_rect(Rect2(c + Vector2(-2, 1), Vector2(4, 4)), col)
		"weapon":
			draw_line(c + Vector2(-4, 4), c + Vector2(4, -4), col, 2.0)
			draw_line(c + Vector2(-4, 0), c + Vector2(0, 4), col, 2.0)
		"meta":
			for k in 4:
				var ang := TAU * k / 4.0 + Game.time
				tri(c, c + Vector2.from_angle(ang - 0.35) * 2.5, c + Vector2.from_angle(ang) * 6.0, col)
				tri(c, c + Vector2.from_angle(ang + 0.35) * 2.5, c + Vector2.from_angle(ang) * 6.0, col)
		_:
			draw_circle(c, 4, col)
