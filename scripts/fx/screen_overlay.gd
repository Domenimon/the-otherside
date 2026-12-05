extends Node2D
## Capa de pantalla: viñeta suave, flash blanco del espejo, hint de controles,
## y en la run: barra de vida de Dawn, cuarto actual, monedas, recarga del
## special y el texto de cada ola. Encima de todo, el velo
## de transición entre escenas.

var _vignette: GradientTexture2D
var _ghost := -1.0   # vida "fantasma" que baja con retraso tras un golpe
var _ghost_hold := 0.0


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
	var d = Game.dawn
	if Game.in_run and d != null and is_instance_valid(d):
		if _ghost < 0.0 or _ghost < d.hp:
			_ghost = d.hp
		elif _ghost > d.hp:
			_ghost_hold -= dt
			if _ghost_hold <= 0.0:
				_ghost = maxf(float(d.hp), _ghost - dt * 40.0)
		if _ghost <= d.hp:
			_ghost_hold = 0.45
	queue_redraw()


func _draw() -> void:
	var size := get_viewport_rect().size
	var half := size.length() * 0.5
	var font := ThemeDB.fallback_font
	draw_texture_rect(_vignette, Rect2(size * 0.5 - Vector2(half, half), Vector2(half, half) * 2), false)
	if Game.mirror_flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.992, 0.984, 1.0, minf(1.0, Game.mirror_flash)))
	draw_string(font, Vector2(12, size.y - 10), "WASD mover · click ataque · click der. heavy · Q special · shift dash",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.604, 0.576, 0.753, 0.4))

	if Game.in_run and Game.dawn != null:
		_hud(font, size)
	if Game.banner_t > 0.0 and Game.banner != "":
		var a := clampf(Game.banner_t / 0.4, 0.0, 1.0)
		draw_string(font, Vector2(0, size.y * 0.8), Game.banner, HORIZONTAL_ALIGNMENT_CENTER, size.x, 26,
			Iso.alpha(Pal.WHITE, 0.85 * a))

	if Game.fade > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Iso.alpha(Game.fade_color, Game.fade))


## Barra de vida (arriba izq.) + recarga del special; cuarto y monedas (arriba der.).
func _hud(font: Font, size: Vector2) -> void:
	var d = Game.dawn
	var r := Rect2(16, 14, 160, 10)
	var mx: float = maxf(1.0, d.max_hp)
	draw_rect(r.grow(2), Color("#171233"))
	draw_rect(r, Color("#2a2245"))
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(_ghost / mx, 0, 1), r.size.y)), Iso.alpha(Pal.WHITE, 0.55))
	var f := clampf(d.hp / mx, 0, 1)
	var col := Pal.MAGENTA if f > 0.3 else Color("#ff3d5a").lerp(Pal.WHITE, 0.25 + 0.25 * sin(Game.time * 10.0))
	draw_rect(Rect2(r.position, Vector2(r.size.x * f, r.size.y)), col)
	draw_rect(Rect2(r.position, Vector2(r.size.x * f, 2)), Iso.alpha(Pal.WHITE, 0.35))
	draw_string(font, Vector2(r.end.x + 8, r.end.y), "%d / %d" % [d.hp, int(mx)],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Iso.alpha(Pal.WHITE, 0.85))
	# special (Q): círculo que se llena al recargar
	var c := Vector2(24, 44)
	var cd: float = Game.weapon.attack("special").cooldown
	var k := 1.0 - clampf(d.cds["special"] / cd, 0, 1)
	draw_circle(c, 9, Color("#171233"))
	if k >= 1.0:
		draw_circle(c, 8, Iso.alpha(Pal.GOLD, 0.85))
	elif k > 0.03:
		var pie := Iso.arc_pts(c, 8, -PI / 2, -PI / 2 + TAU * k, 24)
		pie.insert(0, c)
		draw_colored_polygon(pie, Iso.alpha(Pal.GOLD, 0.4))
	draw_string(font, c + Vector2(-3.5, 4), "Q", HORIZONTAL_ALIGNMENT_LEFT, -1, 11,
		Pal.NIGHT if k >= 1.0 else Iso.alpha(Pal.WHITE, 0.6))
	# cuarto + monedas
	var right := "%s    ◆ %d    ✦ %d" % [Game.room_name(), Game.run_currency, Game.meta_currency]
	draw_string(font, Vector2(0, 24), right, HORIZONTAL_ALIGNMENT_RIGHT, size.x - 16, 13, Iso.alpha(Pal.WHITE, 0.85))


