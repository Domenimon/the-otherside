extends IsoNode
## Echo: duerme en el pasillo, despierta si Dawn pasa cerca moviéndose,
## la sigue a ~40 px con seek suavizado y se echa si Dawn se queda quieta 4 s.

const BW := 16.0
const BH := 8.0
const WAKE_DIST := 60.0
const FOLLOW_DIST := 40.0

var wpos := Vector2(330, 340)
var vel := Vector2.ZERO
var sleeping := true
var wake_t := 0.0
var flip := 1.0
var breathe_t := 0.0
var tail_t := 0.0


func _ready() -> void:
	position = Iso.proj(wpos.x, wpos.y)


func _physics_process(dt: float) -> void:
	var dawn := Game.dawn
	breathe_t += dt
	var to_dawn: Vector2 = dawn.wpos - wpos
	var d := to_dawn.length()

	if sleeping:
		if d < WAKE_DIST and dawn.speed() > 20.0:
			wake_t += dt
			if wake_t > 0.25:
				sleeping = false
				wake_t = 0.0
		else:
			wake_t = 0.0
	else:
		tail_t += dt * 9.0
		var dd := maxf(d, 1.0)
		var want := 0.0
		if dd > FOLLOW_DIST + 4.0:
			want = clampf((dd - FOLLOW_DIST) * 3.2, 0.0, 200.0)
		var target := to_dawn / dd * want
		vel += (target - vel) * (1.0 - exp(-6.0 * dt))
		var p := HouseData.move_axis(wpos.x, wpos.y, vel.x * dt, 0, BW, BH)
		p = HouseData.move_axis(p.x, p.y, 0, vel.y * dt, BW, BH)
		wpos = p
		if absf(vel.x - vel.y) > 6.0:
			flip = -1.0 if (vel.x - vel.y) < 0.0 else 1.0
		if dawn.idle_time > 4.0:
			sleeping = true
			vel = Vector2.ZERO

	position = Iso.proj(wpos.x, wpos.y)
	queue_redraw()


func _draw() -> void:
	shadow(11)
	var breathe := 1.0 + sin(breathe_t * 2.2) * 0.06 if sleeping else 1.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(flip, breathe))
	if sleeping:
		# dormido y enroscado (sheet: Sleeping Curled Up)
		ellipse(Vector2(0, -6), 11, 7, Pal.ECHO_BODY)
		draw_arc(Vector2(-2, -4), 9, PI * 0.3, PI * 1.05, 12, Pal.ECHO_DARK, 3.0)  # cola envolviendo
		draw_circle(Vector2(6, -6), 5.5, Pal.ECHO_BODY)
		draw_rect(Rect2(7, -5, 4.5, 3), Pal.ECHO_CHEST)
		# orejas: izquierda caída, derecha parada
		tri(Vector2(2, -10), Vector2(5, -12), Vector2(3, -6), Pal.ECHO_DARK)
		tri(Vector2(7, -11), Vector2(9, -15), Vector2(11, -10), Pal.ECHO_DARK)
		draw_rect(Rect2(2, -3, 8, 2.5), Pal.COLLAR)
		draw_rect(Rect2(5.5, -0.5, 2, 2), Pal.COLLAR_TAG)
		draw_rect(Rect2(7, -7, 3, 1), Color("#1a120c"))  # ojo cerrado
	else:
		# patas
		for x in [-9, -3, 3, 8]:
			draw_rect(Rect2(x, -4, 3, 4), Pal.ECHO_DARK)
		draw_rect(Rect2(8, -3, 3, 3), Pal.ECHO_CHEST)  # pata delantera blanca (canon)
		round_rect(Rect2(-11, -15, 22, 12), 5, Pal.ECHO_BODY)  # cuerpo
		round_rect(Rect2(4, -12, 7, 8), 3, Pal.ECHO_CHEST)     # pecho blanco
		# cola feliz
		var wag := sin(tail_t) * 0.7
		line_round(Vector2(-11, -12), Vector2(-16, -18 + wag * 4), Pal.ECHO_BODY, 3.0)
		# cabeza
		var h := Vector2(10, -19)
		draw_circle(h, 6, Pal.ECHO_BODY)
		draw_rect(Rect2(h.x + 2, h.y, 5.5, 4), Pal.ECHO_CHEST)        # hocico
		draw_rect(Rect2(h.x + 6.5, h.y + 0.5, 1.8, 1.8), Color("#2a1a10"))
		# orejas: izquierda caída, derecha parada (canon de por vida)
		tri(h + Vector2(-5, -4), h + Vector2(-1, -6), h + Vector2(-4, 2), Pal.ECHO_DARK)
		tri(h + Vector2(1, -5), h + Vector2(3, -11), h + Vector2(5, -5), Pal.ECHO_DARK)
		draw_rect(Rect2(h.x - 4, h.y + 4, 8, 2.5), Pal.COLLAR)
		draw_rect(Rect2(h.x - 1, h.y + 6.5, 2, 2), Pal.COLLAR_TAG)
		draw_rect(Rect2(h.x + 1, h.y - 2, 2, 2), Color("#1a120c"))
	draw_set_transform(Vector2.ZERO)
