extends IsoNode
## Rose: en la cocina frente a la estufa. Se balancea; si Dawn se acerca (<50 px)
## se voltea y aparece un corazón. Sin texto, sin diálogo.

const NEAR_DIST := 50.0

var wpos := Vector2(586, 214)
var flip := 1.0
var sway_t := 0.0
var near := false
var heart_a := 0.0
var heart_t := 0.0
var heart_played := false
var steam_timer := 1.2


func _ready() -> void:
	position = Iso.proj(wpos.x, wpos.y)


func _physics_process(dt: float) -> void:
	var dawn := Game.dawn
	sway_t += dt
	near = wpos.distance_to(dawn.wpos) < NEAR_DIST
	if near:
		flip = -1.0 if (dawn.wpos.x - dawn.wpos.y) < (wpos.x - wpos.y) else 1.0
		heart_a = minf(1.0, heart_a + dt * 4.0)
		heart_t += dt
		if not heart_played:
			Game.sfx.heart()
			heart_played = true
	else:
		heart_a = maxf(0.0, heart_a - dt * 2.0)
		if heart_a == 0.0:
			heart_played = false

	steam_timer -= dt
	if steam_timer <= 0.0:
		steam_timer = 2.4 + randf() * 0.8
		for i in 2 + randi() % 2:
			Game.spawn({
				"p": HouseData.STOVE_STEAM + Vector2(randf() * 8 - 4, 0), "z": 20.0,
				"v": Vector2(randf() - 0.5, randf() - 0.5) * 6, "vz": 14.0 + randf() * 8,
				"life": 1.8, "max": 1.8, "color": Color("#efe8f4"), "size": 2.5, "type": "steam",
			})
	queue_redraw()


func _draw() -> void:
	shadow(9)
	var sway := sin(sway_t * 1.6) * 1.2
	var o := Vector2(sway * 0.4, 0)
	draw_set_transform(o, 0.0, Vector2(flip, 1))
	# zapatos
	draw_rect(Rect2(-5, -3, 4, 3), Color("#c9a26a"))
	draw_rect(Rect2(1, -3, 4, 3), Color("#c9a26a"))
	# vestido dorado + delantal crema
	quad(Vector2(-10, -3), Vector2(10, -3), Vector2(6, -20), Vector2(-6, -20), Pal.ROSE_DRESS)
	quad(Vector2(-5, -4), Vector2(5, -4), Vector2(4, -16), Vector2(-4, -16), Pal.ROSE_APRON)
	# manos
	draw_rect(Rect2(-9, -14, 3, 3), Pal.SKIN)
	draw_rect(Rect2(6, -14, 3, 3), Pal.SKIN)
	# shawl rosa con rombos y flecos (la firma de Rose)
	tri(Vector2(-9, -22), Vector2(9, -22), Vector2(0, -13), Pal.ROSE_SHAWL)
	draw_rect(Rect2(-8, -22, 16, 3), Pal.ROSE_SHAWL_HI)
	var rombo := Color(1, 1, 1, 0.28)
	draw_rect(Rect2(-4, -19, 2, 2), rombo)
	draw_rect(Rect2(2, -19, 2, 2), rombo)
	draw_rect(Rect2(-1, -16, 2, 2), rombo)
	for f in [Rect2(-7, -14, 1.5, 3), Rect2(-3.5, -12, 1.5, 3), Rect2(2, -12, 1.5, 3), Rect2(5.5, -14, 1.5, 3)]:
		draw_rect(f, Pal.ROSE_SHAWL)
	draw_rect(Rect2(4, -21, 2.5, 2.5), Color("#e0577f"))  # rosa bordada
	# cabeza
	var hy := -26.0
	draw_circle(Vector2(0, hy), 5.5, Pal.SKIN)
	draw_arc(Vector2(1.5, hy + 1.5), 2, 0.2, PI * 0.75, 8, Color("#8a5a3a"), 1.0)  # sonrisa
	draw_rect(Rect2(0.5, hy - 1.5, 1.5, 2), Color("#5a3a22"))
	draw_rect(Rect2(3.5, hy - 1.5, 1.5, 2), Color("#5a3a22"))
	# pelo plateado con moño
	arc_fill(Vector2(0, hy - 1.5), 5.5, PI * 0.85, PI * 2.1, Pal.ROSE_HAIR)
	draw_circle(Vector2(-4, hy - 5), 3.2, Pal.ROSE_HAIR)
	draw_circle(Vector2(-4.5, hy - 5.5), 1.4, Color("#eeeef4"))
	draw_set_transform(Vector2.ZERO)

	# corazón sin palabras cuando Dawn se acerca
	if heart_a > 0.0:
		var c := Iso.alpha(Pal.MAGENTA, heart_a)
		var hyy := -40.0 - sin(heart_t * 3.0) * 1.5 - (1.0 - heart_a) * 4.0
		draw_circle(o + Vector2(-2.2, hyy), 2.6, c)
		draw_circle(o + Vector2(2.2, hyy), 2.6, c)
		tri(o + Vector2(-4.7, hyy + 1), o + Vector2(4.7, hyy + 1), o + Vector2(0, hyy + 6.5), c)
