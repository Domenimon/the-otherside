extends IsoNode
## Dawn (jugadora): movimiento 8 dir con aceleración/fricción, dash, y los tres
## ataques del arma equipada (ligero / heavy / special, ver Weapon).
## La lógica vive en coordenadas de mundo; la posición del nodo es la proyección.
## En la casa choca con el AABB del prototipo; en la run usa un CharacterBody2D
## (en coordenadas de mundo, invisible) que le asigna la escena de la run.

const BW := 14.0
const BH := 8.0
const MAX_SPEED := 150.0
const ACCEL := 1400.0
const FRICTION := 1000.0
const DASH_T := 0.15
const DASH_CD := 0.6
const DASH_DIST := 140.0
const INVULN := 1.0       # segundos de invulnerabilidad tras un golpe
const HURT_KNOCK := 260.0

var wpos := Vector2(320, 230)  # posición de mundo (pies)
var vel := Vector2.ZERO
var flip := 1.0
## Ataque en curso: "" (ninguno), "light", "heavy" o "special".
var atk_kind := ""
var atk_phase := ""        # "windup" (cargando) o "active" (puede conectar)
var atk_t := 0.0           # tiempo restante de la fase
var attack_dir := 0.0
var cds := {"light": 0.0, "heavy": 0.0, "special": 0.0}
var attack_counts := {"light": 0, "heavy": 0, "special": 0}
const ACTIONS := {"light": "attack", "heavy": "heavy", "special": "special"}
var dash_t := 0.0
var dash_cd := 0.0
var dash_dir := Vector2.ZERO
var squash := 0.0
var trail: Array[Dictionary] = []
var step_timer := 0.0
var idle_time := 0.0
var bob_t := 0.0

var max_hp := 75
var hp := 75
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
	if Game.in_run:
		max_hp = Game.run_max_hp
		hp = clampi(Game.run_hp, 1, max_hp)
	position = Iso.proj(wpos.x, wpos.y)


func speed() -> float:
	return vel.length()


func _physics_process(dt: float) -> void:
	for k in cds:
		cds[k] = maxf(0.0, cds[k] - dt)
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
		if atk_phase == "windup":
			atk_kind = ""  # el dash cancela la carga
			atk_phase = ""
		Game.sfx.whoosh()

	if dash_t > 0.0:
		dash_t -= dt
		vel = dash_dir * (DASH_DIST / DASH_T)
		trail.append({"p": wpos, "flip": flip, "age": 0.0})
	elif has_input:
		var top := MAX_SPEED * speed_mult()
		vel += dir * ACCEL * dt
		if vel.length() > top:
			vel = vel.normalized() * top
	else:
		var sp := vel.length()
		if sp > 0.0:
			vel = vel / sp * maxf(0.0, sp - FRICTION * dt)

	# ataques: uno a la vez; el special y el heavy tienen prioridad sobre el ligero
	if not locked and atk_kind == "":
		for kind in ["special", "heavy", "light"]:
			if Input.is_action_pressed(ACTIONS[kind]) and cds[kind] <= 0.0:
				_start_attack(kind, mw)
				break
	var lunge := Vector2.ZERO
	if atk_kind != "":
		var a := Game.weapon.attack(atk_kind)
		atk_t -= dt
		if atk_phase == "windup":
			attack_dir = (mw - wpos).angle()  # se puede apuntar mientras carga
			if atk_t <= 0.0:
				_begin_active(a)
		elif atk_phase == "active":
			if a.active > 0.0:
				lunge = Vector2.from_angle(attack_dir) * (a.lunge / a.active)
			_apply_hits(a)
			if atk_t <= 0.0:
				atk_kind = ""
				atk_phase = ""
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


func speed_mult() -> float:
	var m: float = Game.run_mods.get("speed", 1.0) if Game.in_run else 1.0
	if atk_kind != "":
		m *= Game.weapon.attack(atk_kind).move
	return m


## Progreso 0..1 de la fase activa del ataque en curso.
func atk_progress() -> float:
	if atk_phase != "active":
		return 0.0
	var a := Game.weapon.attack(atk_kind)
	return clampf(1.0 - atk_t / a.active, 0.0, 1.0)


func _start_attack(kind: String, mw: Vector2) -> void:
	var a := Game.weapon.attack(kind)
	atk_kind = kind
	attack_dir = (mw - wpos).angle()
	cds[kind] = a.cooldown
	attack_counts[kind] += 1
	Game.stats[kind] = Game.stats.get(kind, 0) + 1
	if a.windup > 0.0:
		atk_phase = "windup"
		atk_t = a.windup
		Game.sfx.charge(kind)
	else:
		_begin_active(a)


func _begin_active(a: Dictionary) -> void:
	atk_phase = "active"
	atk_t = a.active
	swing_id += 1
	var col: Color = a.color
	if a.shape == "ring":
		Game.burst(wpos, 12, 18, col, 160, 0.45)
		Game.shake = maxf(Game.shake, 4.0)
		Game.sfx.special()
		return
	for i in (4 if atk_kind == "light" else 9):
		var ang := attack_dir + (randf() - 0.5) * 2.0
		Game.spawn({
			"p": wpos + Vector2.from_angle(ang) * a.range * 0.8, "z": 10.0,
			"v": Vector2.from_angle(ang) * 60, "vz": 20.0,
			"life": 0.25, "max": 0.25, "color": col, "size": 2.0, "type": "spark",
		})
	if atk_kind == "heavy":
		Game.sfx.heavy()
	else:
		Game.sfx.puff()


## Un enemigo recibe como máximo un golpe por swing (swing_id).
func _apply_hits(a: Dictionary) -> void:
	var dmg: float = a.damage * (Game.run_mods.get("damage", 1.0) if Game.in_run else 1.0)
	for e in get_tree().get_nodes_in_group("enemies"):
		if not e.active() or e.last_swing == swing_id:
			continue
		var off: Vector2 = e.wpos - wpos
		var hit := false
		if a.shape == "ring":
			hit = off.length() < a.range * atk_progress() + e.radius
		else:
			hit = off.length() < a.range + e.radius \
				and absf(angle_difference(attack_dir, off.angle())) < a.arc
		if hit:
			e.last_swing = swing_id
			e.take_hit(dmg, off.normalized() if off.length() > 0.01 else Vector2.RIGHT, a.knock)
			Game.shake = maxf(Game.shake, a.shake)


## Golpe recibido. Devuelve true si entró (el dash y la invulnerabilidad lo esquivan).
func hurt(from: Vector2, dmg := 10) -> bool:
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
	if atk_kind == "special":
		# el osito en alto: la onda sale de él
		t = origin + Vector2(0, -46 - bob)
		draw_circle(t + Vector2(0, -3), 9.0, Iso.alpha(Pal.GOLD, 0.25 + 0.2 * sin(Game.time * 30.0)))
	elif atk_kind == "heavy" and atk_phase == "windup":
		# carga: el osito atrás y arriba, brillando magenta
		var k: float = 1.0 - atk_t / Game.weapon.attack("heavy").windup
		t = origin + Vector2(-flip * (10 + 4 * k), -20 - 8 * k)
		draw_circle(t + Vector2(0, -3), 5.0 + 6.0 * k, Iso.alpha(Pal.MAGENTA, 0.2 + 0.35 * k))
	elif atk_phase == "active":
		var prog := atk_progress()
		var reach := 16.0 if atk_kind == "light" else 21.0
		var a0 := atan2((sin(attack_dir) + cos(attack_dir)) / 2.0, cos(attack_dir) - sin(attack_dir))
		var a := a0 - (PI / 3.0) * flip + (TAU / 3.0) * prog * flip
		t = origin + Vector2(cos(a) * reach, -12 + sin(a) * reach * 0.56)
	else:
		t = origin + Vector2(flip * 11, -11 - bob)
	draw_rect(Rect2(t.x - 3, t.y - 4, 6, 8), Pal.TEDDY)
	draw_circle(t + Vector2(0, -6), 3.2, Pal.TEDDY)
	draw_circle(t + Vector2(0, -5.2), 1.6, Pal.TEDDY_HI)
	draw_rect(Rect2(t.x - 3.5, t.y - 9.5, 2, 2), Color("#6b4229"))
	draw_rect(Rect2(t.x + 1.5, t.y - 9.5, 2, 2), Color("#6b4229"))
