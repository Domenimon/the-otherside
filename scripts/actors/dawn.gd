extends IsoNode
## Dawn (jugadora): movimiento 8 dir con aceleración/fricción, ataque con teddy, dash.
## La lógica vive en coordenadas de mundo; la posición del nodo es la proyección.
## En la casa choca con el AABB del prototipo; en la run usa un CharacterBody2D
## (en coordenadas de mundo, invisible) que le asigna la escena de la run.

const BW := 14.0
const BH := 8.0
const MAX_SPEED := 150.0
const ACCEL := 1400.0
const FRICTION := 1000.0
const ATTACK_T := 0.15
const ATTACK_CD := 0.35
const LUNGE := 8.0
const DASH_T := 0.15
const DASH_CD := 0.6
const DASH_DIST := 140.0
const MAX_HP := 3
const INVULN := 1.0       # segundos de invulnerabilidad tras un golpe
const HURT_KNOCK := 260.0

var wpos := Vector2(320, 230)  # posición de mundo (pies)
var vel := Vector2.ZERO
var flip := 1.0
var attack_t := 0.0
var attack_cd := 0.0
var attack_dir := 0.0
var dash_t := 0.0
var dash_cd := 0.0
var dash_dir := Vector2.ZERO
var squash := 0.0
var trail: Array[Dictionary] = []
var step_timer := 0.0
var idle_time := 0.0
var bob_t := 0.0

var hp := MAX_HP
var invuln_t := 0.0
var hurt_t := 0.0          # flash rojo tras recibir daño
var dead := false
var swing_id := 0          # cada swing tiene id: un enemigo recibe un solo golpe por swing
var body: CharacterBody2D  # solo en la run

## Para pruebas automatizadas: si no es null, reemplaza el input del teclado / la mira.
var scripted_input = null
var scripted_aim = null


func _ready() -> void:
	Game.dawn = self
	position = Iso.proj(wpos.x, wpos.y)


func speed() -> float:
	return vel.length()


func _physics_process(dt: float) -> void:
	attack_cd = maxf(0.0, attack_cd - dt)
	dash_cd = maxf(0.0, dash_cd - dt)
	squash = maxf(0.0, squash - dt * 6.0)
	invuln_t = maxf(0.0, invuln_t - dt)
	hurt_t = maxf(0.0, hurt_t - dt)
	var mw: Vector2 = Game.mouse_world if scripted_aim == null else scripted_aim
	var locked := dead or Game.transitioning()

	# input en pantalla -> mundo
	var s := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if scripted_input != null:
		s = scripted_input
	if locked:
		s = Vector2.ZERO
	var sx := signf(s.x)
	var sy := signf(s.y)
	var has_input := sx != 0.0 or sy != 0.0
	var dir := Iso.screen_dir_to_world(sx, sy)

	# dash
	if not locked and Input.is_action_pressed("dash") and dash_cd <= 0.0 and dash_t <= 0.0:
		var dd := dir
		if not has_input:
			dd = Vector2.from_angle((mw - wpos).angle())
		dash_t = DASH_T
		dash_cd = DASH_CD
		dash_dir = dd
		squash = 1.0
		Game.sfx.whoosh()

	if dash_t > 0.0:
		dash_t -= dt
		vel = dash_dir * (DASH_DIST / DASH_T)
		trail.append({"p": wpos, "flip": flip, "age": 0.0})
	elif has_input:
		vel += dir * ACCEL * dt
		if vel.length() > MAX_SPEED:
			vel = vel.normalized() * MAX_SPEED
	else:
		var sp := vel.length()
		if sp > 0.0:
			vel = vel / sp * maxf(0.0, sp - FRICTION * dt)

	# ataque
	if not locked and Input.is_action_pressed("attack") and attack_cd <= 0.0:
		attack_t = ATTACK_T
		attack_cd = ATTACK_CD
		swing_id += 1
		attack_dir = (mw - wpos).angle()
		for i in 4:
			var a := attack_dir + (randf() - 0.5) * 2.0
			Game.spawn({
				"p": wpos + Vector2.from_angle(a) * 24, "z": 10.0,
				"v": Vector2.from_angle(a) * 60, "vz": 20.0,
				"life": 0.25, "max": 0.25, "color": Pal.CYAN, "size": 2.0, "type": "spark",
			})
		Game.sfx.puff()
	var lunge := Vector2.ZERO
	if attack_t > 0.0:
		attack_t -= dt
		lunge = Vector2.from_angle(attack_dir) * (LUNGE / ATTACK_T)

	if body != null:
		body.position = wpos
		body.velocity = vel + lunge
		body.move_and_slide()
		wpos = body.position
	else:
		var p := HouseData.move_axis(wpos.x, wpos.y, (vel.x + lunge.x) * dt, 0, BW, BH)
		p = HouseData.move_axis(p.x, p.y, 0, (vel.y + lunge.y) * dt, BW, BH)
		wpos = Vector2(clampf(p.x, 20, 940), clampf(p.y, 20, 530))

	# facing en pantalla (flip horizontal hacia el cursor)
	flip = -1.0 if (mw.x - mw.y) < (wpos.x - wpos.y) else 1.0

	for t in trail:
		t.age += dt
	trail = trail.filter(func(t): return t.age < 0.3)

	var spd := vel.length()
	if spd > 30.0 and dash_t <= 0.0:
		bob_t += dt * spd / 12.0
		step_timer -= dt
		if step_timer <= 0.0:
			Game.sfx.step()
			step_timer = 0.28
	else:
		step_timer = 0.05
	idle_time = idle_time + dt if spd < 8.0 else 0.0

	position = Iso.proj(wpos.x, wpos.y)
	queue_redraw()


func is_dashing() -> bool:
	return dash_t > 0.0


## Golpe recibido. Devuelve true si entró (el dash y la invulnerabilidad lo esquivan).
func hurt(from: Vector2, dmg := 1) -> bool:
	if dead or invuln_t > 0.0 or dash_t > 0.0:
		return false
	hp -= dmg
	invuln_t = INVULN
	hurt_t = 0.18
	var away := (wpos - from)
	vel = (away.normalized() if away.length() > 0.01 else Vector2.RIGHT) * HURT_KNOCK
	squash = 1.0
	Game.shake = maxf(Game.shake, 6.0)
	Game.burst(wpos, 14, 10, Pal.WHITE, 110)
	if hp <= 0:
		hp = 0
		dead = true
		vel = Vector2.ZERO
		Game.sfx.die()
	else:
		Game.sfx.hurt()
	return true


func _draw() -> void:
	if dead:
		# Dawn se encoge y se apaga (sin violencia gráfica): solo se hace un ovillo
		shadow(8)
		ellipse(Vector2(0, -6), 11, 7, Pal.PONCHO)
		draw_circle(Vector2(-4, -11), 5.5, Pal.SKIN)
		draw_circle(Vector2(-8, -11), 2.6, Pal.WHITE)
		draw_circle(Vector2(-1, -12), 2.6, Pal.WHITE)
		return
	# parpadeo mientras es invulnerable
	if invuln_t > 0.0 and fmod(invuln_t, 0.14) < 0.05:
		return
	modulate = Color(1.6, 0.7, 0.7) if hurt_t > 0.0 else Color.WHITE

	var bob := sin(bob_t * 2.4) * 1.2 if vel.length() > 30.0 else 0.0
	var origin := Vector2(0, bob * 0.3)
	shadow(10)

	draw_set_transform(origin, 0.0, Vector2((1.0 + squash * 0.22) * flip, 1.0 - squash * 0.18))
	# botas índigo + pantalón crema
	draw_rect(Rect2(-5, -5, 4, 5), Pal.BOOTS)
	draw_rect(Rect2(1, -5, 4, 5), Pal.BOOTS)
	draw_rect(Rect2(-5, -9, 4, 4), Pal.PANTS)
	draw_rect(Rect2(1, -9, 4, 4), Pal.PANTS)
	# poncho cian oversize con ruedo magenta
	draw_colored_polygon(PackedVector2Array([
		Vector2(-11, -8), Vector2(0, -6), Vector2(11, -8), Vector2(6, -23), Vector2(-6, -23)]), Pal.PONCHO)
	draw_polyline(PackedVector2Array([Vector2(-10.5, -8.5), Vector2(0, -6.5), Vector2(10.5, -8.5)]), Pal.PONCHO_HEM, 2.0)
	draw_rect(Rect2(-4, -25, 8, 4), Iso.shade(Pal.PONCHO, 0.85))  # cuello
	draw_rect(Rect2(-11, -12, 3, 4), Color("#3a3450"))             # guante sin dedos
	# cabeza
	var hy := -30.0 - bob
	draw_circle(Vector2(0, hy), 6.5, Pal.SKIN)
	draw_rect(Rect2(2, hy + 2, 2, 1.5), Color(1, 0.47, 0.47, 0.35))  # rubor
	draw_rect(Rect2(1, hy - 1, 2, 2.5), Color("#5a3a22"))            # ojos cafés
	draw_rect(Rect2(4.5, hy - 1, 2, 2.5), Color("#5a3a22"))
	# fleco + copete
	arc_fill(Vector2(0, hy - 2), 6.5, PI * 0.95, PI * 2.02, Pal.DAWN_HAIR)
	draw_rect(Rect2(-6.5, hy - 3, 5, 4), Pal.DAWN_HAIR)
	# coleta grande que fluye atrás
	ellipse(Vector2(-8, hy - 4), 5, 3.5, Pal.DAWN_HAIR, -0.5)
	ellipse(Vector2(-12, hy + 1), 4.5, 3, Pal.DAWN_HAIR, -0.9)
	ellipse(Vector2(-14, hy + 7), 3.5, 2.6, Pal.DAWN_HAIR, -1.2)
	ellipse(Vector2(-9, hy - 4), 2.2, 1.4, Pal.DAWN_HAIR_HI, -0.5)
	ellipse(Vector2(-13, hy + 4), 1.8, 1.2, Pal.DAWN_HAIR_HI, -1.0)
	# orejeras blancas: su casco de heroína
	draw_circle(Vector2(-5.5, hy + 1), 3, Pal.WHITE)
	draw_circle(Vector2(5.5, hy + 1), 3, Pal.WHITE)
	draw_arc(Vector2(0, hy - 1), 7, PI * 1.15, PI * 1.85, 10, Color("#c9c4d4"), 2.0)
	draw_set_transform(Vector2.ZERO)

	# teddy bear (el primer regalo, la primera arma) — en espacio de pantalla
	var t: Vector2
	if attack_t > 0.0:
		var prog := 1.0 - attack_t / ATTACK_T
		var a0 := atan2((sin(attack_dir) + cos(attack_dir)) / 2.0, cos(attack_dir) - sin(attack_dir))
		var a := a0 - (PI / 3.0) * flip + (TAU / 3.0) * prog * flip
		t = origin + Vector2(cos(a) * 16, -12 + sin(a) * 9)
	else:
		t = origin + Vector2(flip * 11, -11 - bob)
	draw_rect(Rect2(t.x - 3, t.y - 4, 6, 8), Pal.TEDDY)
	draw_circle(t + Vector2(0, -6), 3.2, Pal.TEDDY)
	draw_circle(t + Vector2(0, -5.2), 1.6, Pal.TEDDY_HI)
	draw_rect(Rect2(t.x - 3.5, t.y - 9.5, 2, 2), Color("#6b4229"))
	draw_rect(Rect2(t.x + 1.5, t.y - 9.5, 2, 2), Color("#6b4229"))
