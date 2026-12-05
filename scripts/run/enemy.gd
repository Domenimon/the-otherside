extends IsoNode
## Enemigos placeholder del Reino. Formas abstractas a propósito:
## [CONFIRMAR] su diseño real con Joao — la biblia todavía no los define.
##
##   "chaser"  (espiral): lento, te persigue sin parar. Te obliga a pegarle.
##   "charger" (rombo):   se acerca, avisa en naranja, embiste en línea recta y
##                        queda aturdido si choca. Te obliga a esquivar con el dash.

const COL_BODY := Color("#2a1d4d")
const COL_LIT := Color("#6a58b8")
const COL_THREAD := Color("#d9d2ff")
const COL_WARN := Color("#ff7a3d")

const SPAWN_T := 0.9
const DIE_T := 0.35

var kind := "chaser"
var wpos := Vector2.ZERO
var vel := Vector2.ZERO
var hp := 30.0
var max_hp := 30.0
var radius := 9.0
var body: CharacterBody2D

var spawn_t := SPAWN_T
var die_t := 0.0
var dying := false
var hit_flash := 0.0
var knock := Vector2.ZERO
var last_swing := -1
var spin := 0.0

# charger
var state := "approach"   # approach · telegraph · charge · recover
var state_t := 0.0
var charge_dir := Vector2.ZERO


func setup(k: String, at: Vector2) -> void:
	kind = k
	wpos = at
	# vida y daño en la escala de Dawn (75 HP). Valores de tuning, no canon.
	if kind == "charger":
		hp = 20.0
	else:
		hp = 30.0
	max_hp = hp
	radius = 10.0
	spin = randf() * TAU
	position = Iso.proj(wpos.x, wpos.y)


func _ready() -> void:
	body = CharacterBody2D.new()
	body.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	body.collision_layer = 4          # enemigos
	body.collision_mask = 1 | 4       # paredes + otros enemigos (se separan entre sí)
	var cs := CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = radius
	cs.shape = sh
	body.add_child(cs)
	body.position = wpos
	Game.physics_root.add_child(body)


func alive() -> bool:
	return not dying


func active() -> bool:
	return spawn_t <= 0.0 and not dying


func _physics_process(dt: float) -> void:
	spin += dt * (6.0 if state == "charge" else 2.0)
	hit_flash = maxf(0.0, hit_flash - dt)
	if spawn_t > 0.0:
		spawn_t -= dt
		queue_redraw()
		return
	if dying:
		die_t += dt
		if die_t >= DIE_T:
			queue_free()
		queue_redraw()
		return

	var d = Game.dawn
	if d.dead:
		# Dawn cayó: el Reino se queda quieto
		vel = vel.lerp(Vector2.ZERO, 1.0 - exp(-6.0 * dt))
		knock = Vector2.ZERO
		body.velocity = vel
		body.move_and_slide()
		wpos = body.position
		position = Iso.proj(wpos.x, wpos.y)
		queue_redraw()
		return
	var to: Vector2 = d.wpos - wpos
	var dist := to.length()
	var dir := to / dist if dist > 0.01 else Vector2.ZERO

	if kind == "chaser":
		vel = vel.lerp(dir * 48.0, 1.0 - exp(-4.0 * dt))
	else:
		_charger(dt, dir, dist)

	# daño por contacto: la embestida pega más fuerte
	if dist < radius + 7.0 and state != "recover":
		d.hurt(wpos, contact_damage())

	knock = knock.move_toward(Vector2.ZERO, 900.0 * dt)
	body.position = wpos
	body.velocity = vel + knock
	body.move_and_slide()
	if state == "charge" and body.get_slide_collision_count() > 0:
		# se estrelló contra un pilar o el borde: queda aturdido
		_set_state("recover", 1.1)
		Game.shake = maxf(Game.shake, 3.0)
		Game.burst(wpos, 16, 6, COL_THREAD, 70)
		Game.sfx.hit()
	wpos = body.position
	position = Iso.proj(wpos.x, wpos.y)
	queue_redraw()


func _charger(dt: float, dir: Vector2, dist: float) -> void:
	state_t -= dt
	match state:
		"approach":
			vel = vel.lerp(dir * 34.0, 1.0 - exp(-4.0 * dt))
			if dist < 170.0 and state_t <= 0.0:
				_set_state("telegraph", 0.65)
				charge_dir = dir
				Game.sfx.telegraph()
		"telegraph":
			vel = vel.lerp(Vector2.ZERO, 1.0 - exp(-10.0 * dt))
			charge_dir = charge_dir.slerp(dir, 1.0 - exp(-3.0 * dt))  # apunta, pero lento
			if state_t <= 0.0:
				_set_state("charge", 0.5)
		"charge":
			vel = charge_dir * 340.0
			if state_t <= 0.0:
				_set_state("recover", 0.7)
		"recover":
			vel = vel.lerp(Vector2.ZERO, 1.0 - exp(-8.0 * dt))
			if state_t <= 0.0:
				_set_state("approach", 0.4)


func _set_state(s: String, t: float) -> void:
	state = s
	state_t = t


func contact_damage() -> int:
	if kind == "charger" and state == "charge":
		return 18
	return 10


## Golpe de Dawn (lo llama Dawn según la forma del ataque de su arma).
func take_hit(dmg: float, away: Vector2, knock_force: float) -> void:
	hp -= dmg
	hit_flash = 0.12
	knock = away * knock_force
	Game.shake = maxf(Game.shake, 3.0)
	Game.burst(wpos, 14, 6, Pal.CYAN, 90)
	Game.sfx.hit()
	if kind == "charger" and state == "telegraph":
		_set_state("recover", 0.5)  # pegarle mientras avisa lo interrumpe
	if hp <= 0.0:
		dying = true
		vel = Vector2.ZERO
		body.queue_free()
		Game.burst(wpos, 14, 16, COL_THREAD, 130, 0.5)
		Game.sfx.enemy_die()


func _exit_tree() -> void:
	if is_instance_valid(body):
		body.queue_free()


func _draw() -> void:
	if spawn_t > 0.0:
		_draw_spawn()
		return
	var k := 1.0
	if dying:
		k = 1.0 - die_t / DIE_T
		modulate = Color(1, 1, 1, k)
	else:
		modulate = Color(2.0, 2.0, 2.0) if hit_flash > 0.0 else Color.WHITE
	shadow(radius * k)
	if kind == "chaser":
		_draw_chaser(k)
	else:
		_draw_charger(k)


## Marca de aparición: un aro de hilo que se cierra sobre el punto.
func _draw_spawn() -> void:
	var p := 1.0 - spawn_t / SPAWN_T
	var rad := lerpf(34.0, radius, p)
	var pts := PackedVector2Array()
	for i in 33:
		var a := TAU * i / 32.0
		pts.append(Vector2(cos(a) * rad, sin(a) * rad * 0.5))
	draw_polyline(pts, Iso.alpha(COL_THREAD, 0.25 + 0.6 * p), 1.5)
	if p > 0.6:
		ellipse(Vector2(0, -12 * (p - 0.6) / 0.4), radius * (p - 0.6) * 2.5, radius * (p - 0.6) * 2.5,
			Iso.alpha(COL_BODY, 0.8))


## Espiral: ovillo oscuro flotando con un hilo claro girando alrededor.
func _draw_chaser(k: float) -> void:
	var bob := sin(Game.time * 3.0 + spin) * 1.5
	var c := Vector2(0, -16 + bob)
	draw_circle(c, 12.0 * k, Iso.alpha(COL_THREAD, 0.12))   # halo para leerse sobre el piso
	draw_circle(c, 10.0 * k, COL_THREAD)
	draw_circle(c, 9.0 * k, COL_BODY)
	draw_circle(c + Vector2(-2, -2), 5.5 * k, COL_LIT)
	var pts := PackedVector2Array()
	for i in 40:
		var t := float(i) / 39.0
		var a := spin + t * TAU * 1.6
		var rr := (4.0 + t * 10.0) * k
		pts.append(c + Vector2(cos(a) * rr, sin(a) * rr * 0.55))
	draw_polyline(pts, COL_THREAD, 1.5)
	draw_circle(c + Vector2(2, -1), 1.6, COL_THREAD)


## Rombo: octaedro de pie que gira; naranja cuando va a embestir.
func _draw_charger(k: float) -> void:
	var warn := state == "telegraph"
	var stunned := state == "recover"
	var jitter := Vector2(randf_range(-1, 1), 0) if warn else Vector2.ZERO
	var top := Vector2(0, -36) * k + jitter
	var mid := -21.0 * k
	var bot := Vector2(0, -6) * k + jitter
	var w := 11.0 * k
	var sx := cos(spin)
	var lit := COL_WARN if warn else COL_LIT
	var dark := Iso.shade(COL_WARN, 0.6) if warn else COL_BODY
	if stunned:
		lit = Iso.shade(COL_LIT, 0.6)
	var l := Vector2(-w, mid) + jitter
	var r := Vector2(w, mid) + jitter
	var f := Vector2(w * sx, mid + 2) + jitter
	tri(top, l, f, lit)
	tri(top, f, r, dark)
	tri(bot, l, f, dark)
	tri(bot, f, r, Iso.shade(dark, 0.8))
	if warn:
		# línea de aviso en el piso hacia donde va a embestir
		var a := (1.0 - state_t / 0.65)
		var to := Iso.proj(wpos.x + charge_dir.x * 150, wpos.y + charge_dir.y * 150) - position
		draw_line(Vector2.ZERO, to, Iso.alpha(COL_WARN, 0.15 + 0.35 * a), 3.0)
	if stunned:
		for i in 3:
			var a := Game.time * 4.0 + TAU * i / 3.0
			draw_circle(Vector2(cos(a) * 9, -42 + sin(a) * 3), 1.5, COL_THREAD)
