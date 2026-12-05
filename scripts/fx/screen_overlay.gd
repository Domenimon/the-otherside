extends Node2D
## Capa de pantalla: viñeta suave, flash blanco del espejo, hint de controles,
## y en la run: corazones de Dawn y el texto de cada ola. Encima de todo, el velo
## de transición entre escenas.

var _vignette: GradientTexture2D


func _ready() -> void:
	var size := get_viewport_rect().size
	var half := size.length() * 0.5
	var g := Gradient.new()
	g.set_offset(0, 0.45 * size.y / half)
	g.set_color(0, Color(0.024, 0.016, 0.07, 0.0))
	g.set_offset(1, 0.95 * size.y / half)
	g.set_color(1, Color(0.024, 0.016, 0.07, 0.4))
	_vignette = GradientTexture2D.new()
	_vignette.gradient = g
	_vignette.fill = GradientTexture2D.FILL_RADIAL
	_vignette.fill_from = Vector2(0.5, 0.5)
	_vignette.fill_to = Vector2(1.0, 0.5)
	_vignette.width = 256
	_vignette.height = 256


func _process(dt: float) -> void:
	Game.banner_t = maxf(0.0, Game.banner_t - dt)
	queue_redraw()


func _draw() -> void:
	var size := get_viewport_rect().size
	var half := size.length() * 0.5
	var font := ThemeDB.fallback_font
	draw_texture_rect(_vignette, Rect2(size * 0.5 - Vector2(half, half), Vector2(half, half) * 2), false)
	if Game.mirror_flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.992, 0.984, 1.0, minf(1.0, Game.mirror_flash)))
	draw_string(font, Vector2(12, size.y - 10), "WASD mover · click ataque · shift dash",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.604, 0.576, 0.753, 0.4))

	if Game.in_run and Game.dawn != null:
		for i in Game.dawn.MAX_HP:
			_heart(Vector2(22 + i * 22, 22), i < Game.dawn.hp)
	if Game.banner_t > 0.0 and Game.banner != "":
		var a := clampf(Game.banner_t / 0.4, 0.0, 1.0)
		draw_string(font, Vector2(0, size.y * 0.3), Game.banner, HORIZONTAL_ALIGNMENT_CENTER, size.x, 26,
			Iso.alpha(Pal.WHITE, 0.85 * a))

	if Game.fade > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Iso.alpha(Game.fade_color, Game.fade))


## Corazón de píxel: lleno en magenta, vacío como contorno tenue.
func _heart(c: Vector2, full: bool) -> void:
	var pts := PackedVector2Array([
		c + Vector2(0, 7), c + Vector2(-8, -1), c + Vector2(-8, -4), c + Vector2(-5, -7),
		c + Vector2(-2, -7), c + Vector2(0, -4), c + Vector2(2, -7), c + Vector2(5, -7),
		c + Vector2(8, -4), c + Vector2(8, -1)])
	if full:
		draw_colored_polygon(pts, Pal.MAGENTA)
		draw_rect(Rect2(c + Vector2(-5, -5), Vector2(2, 2)), Iso.alpha(Pal.WHITE, 0.7))
	else:
		pts.append(pts[0])
		draw_polyline(pts, Color(0.8, 0.77, 0.95, 0.35), 1.5)
