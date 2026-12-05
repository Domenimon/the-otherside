extends Node
## Recorrido automático para verificar el juego sin intervención:
##   Godot --path . -- --autotest [--shots=/ruta/carpeta] [--fast]
## Vive en /root para sobrevivir a los cambios de escena. Recorre la casa,
## cruza el espejo, pelea la run con un bot, vuelve por el portal, hace una
## segunda run dejándose caer y verifica que Dawn despierte en su cama.
## Imprime el log y "RESULT PASS/FAIL".

var dir := ""
var log_lines: PackedStringArray = []
var fails: PackedStringArray = []
var bot := false
var hold := false
var shot_telegraph := false
var min_hp := 99
var last_hp := 3


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			dir = a.trim_prefix("--shots=")
		if a == "--fast":
			Engine.physics_ticks_per_second = 120
			Engine.time_scale = 2.0
	if dir != "":
		DirAccess.make_dir_recursive_absolute(dir)
	_plan()


func scene() -> Node:
	return get_tree().current_scene


func scene_name() -> String:
	return scene().name if scene() != null else ""


func _plan() -> void:
	# --- casa ---
	await _secs(0.6)
	await _shot("01-casa")
	Input.action_press("attack")
	await _secs(0.08)
	await _shot("02-ataque-casa")
	Input.action_release("attack")
	await _secs(0.3)
	_goto(Vector2(870, 318))  # tocar el espejo
	await _secs(0.12)
	await _shot("03-espejo-flash")
	if not await _until(func(): return scene_name() == "Run", 6.0, "cruzar a la run"):
		return _finish()

	# --- run 1: el bot pelea ---
	await _secs(0.4)
	await _shot("04-run-entrada")
	await _secs(1.6)
	await _shot("05-ola-1")
	bot = true
	if not await _until(func(): return _dawn_dead() or _wave() >= 2, 90.0, "llegar a la ola 3"):
		return _finish()
	await _secs(1.3)
	await _shot("07-ola-3")
	if not await _until(func(): return _dawn_dead() or _portal() != null, 120.0, "limpiar las 3 olas"):
		return _finish()
	if _dawn_dead():
		_check(false, "el bot murió en la run 1 (min_hp=%d)" % min_hp)
		return _finish()
	hold = true  # que el bot espere frente al espejo para la captura
	await _secs(1.0)
	await _shot("08-portal")
	hold = false
	if not await _until(func(): return scene_name() == "Main", 15.0, "volver por el portal"):
		return _finish()
	bot = false
	Game.dawn.scripted_input = null
	await _secs(0.8)
	await _shot("09-vuelta-espejo")
	_check(Game.dawn.wpos.distance_to(Vector2(850, 318)) < 4.0, "aparece frente al espejo al volver")
	_check(Game.clears == 1, "clears == 1")

	# --- run 2: Dawn se queda quieta y cae ---
	await _secs(0.3)
	_goto(Vector2(870, 318))
	if not await _until(func(): return scene_name() == "Run", 6.0, "cruzar a la run 2"):
		return _finish()
	if not await _until(func(): return _dawn_dead(), 60.0, "caer en la run 2"):
		return _finish()
	await _secs(0.4)
	await _shot("10-cae")
	if not await _until(func(): return scene_name() == "Main", 8.0, "volver a casa tras caer"):
		return _finish()
	await _secs(0.9)
	await _shot("11-despierta-cama")
	_check(Game.dawn.wpos.distance_to(Vector2(165, 92)) < 4.0, "despierta junto a su cama")
	_check(Game.deaths == 1, "deaths == 1")
	_check(Game.runs == 2, "runs == 2")
	_finish()


func _physics_process(_dt: float) -> void:
	var d = Game.dawn
	if d == null or not is_instance_valid(d):
		return
	if bot and scene_name() == "Run":
		if d.hp < last_hp:
			var why := ""
			for e in scene().enemies():
				if e.active() and e.wpos.distance_to(d.wpos) < 24.0:
					why += "%s/%s " % [e.kind, e.state if e.kind == "charger" else "-"]
			log_lines.append("  golpe a Dawn hp=%d ola=%d por: %s" % [d.hp, scene().wave + 1, why])
		last_hp = d.hp
		min_hp = mini(min_hp, d.hp)
	if bot and scene_name() == "Run" and not d.dead:
		_bot(d)


## Bot simple: persigue al enemigo más cercano y le pega; esquiva embestidas
## y amontonamientos con el dash; al final camina al espejo.
func _bot(d) -> void:
	Input.action_release("dash")
	var run := scene()
	if run.portal != null:
		Input.action_release("attack")
		if hold:
			_walk_to(d, run.portal.wpos + Vector2(0, 60))
		else:
			_walk_to(d, run.portal.wpos)
		return
	var target = null
	var best := 1e9
	var crowd := Vector2.ZERO
	var crowd_n := 0
	for e in run.enemies():
		if not e.active():
			continue
		var dist: float = e.wpos.distance_to(d.wpos)
		if dist < best:
			best = dist
			target = e
		if dist < 20.0 and e.state != "recover":
			crowd += e.wpos
			crowd_n += 1
		# embestida que viene hacia Dawn: dash perpendicular
		if e.kind == "charger" and e.state == "telegraph":
			if not shot_telegraph and dir != "":
				shot_telegraph = true
				_shot("06-rombo-avisa")
			if e.state_t < 0.22 and dist < 220.0 and d.dash_cd <= 0.0:
				var perp: Vector2 = e.charge_dir.orthogonal()
				_steer(d, perp if perp.dot(d.wpos - e.wpos) >= 0.0 else -perp)
				Input.action_press("dash")
				return
	if crowd_n >= 2 and d.dash_cd <= 0.0:
		_steer(d, (d.wpos - crowd / crowd_n).normalized())
		Input.action_press("dash")
		return
	if target == null:
		Input.action_release("attack")
		_walk_to(d, Arena.C)
		return
	d.scripted_aim = target.wpos
	# otro enemigo encima que no es el objetivo: alejarse de él
	for e in run.enemies():
		if e != target and e.active() and e.state != "recover" and e.wpos.distance_to(d.wpos) < 30.0:
			_steer(d, (d.wpos - e.wpos).normalized())
			Input.action_press("attack")
			return
	if best < 36.0:
		Input.action_press("attack")
		# muy cerca: retrocede mientras pega (los golpes ya lo empujan)
		if best < 22.0:
			_steer(d, (d.wpos - target.wpos).normalized())
		else:
			d.scripted_input = Vector2.ZERO
	else:
		Input.action_release("attack")
		_walk_to(d, target.wpos)


func _walk_to(d, p: Vector2) -> void:
	if d.wpos.distance_to(p) < 6.0:
		d.scripted_input = Vector2.ZERO
	else:
		_steer(d, (p - d.wpos).normalized())


## Dirección de mundo -> input de pantalla (inverso de Iso.screen_dir_to_world).
func _steer(d, w: Vector2) -> void:
	var s := Vector2(w.x - w.y, (w.x + w.y) * 0.5)
	# el input es de 8 direcciones: cuantiza con umbral para no quedar en diagonal falsa
	var q := Vector2(signf(s.x) if absf(s.x) > 0.35 * s.length() else 0.0,
		signf(s.y) if absf(s.y) > 0.35 * s.length() else 0.0)
	d.scripted_input = q


func _wave() -> int:
	return scene().wave if scene_name() == "Run" else -1


func _portal():
	return scene().portal if scene_name() == "Run" else null


func _dawn_dead() -> bool:
	return Game.dawn != null and is_instance_valid(Game.dawn) and Game.dawn.dead


func _goto(p: Vector2) -> void:
	var d = Game.dawn
	d.wpos = p
	d.vel = Vector2.ZERO


func _secs(t: float) -> void:
	await get_tree().create_timer(t, true, true).timeout


func _until(cond: Callable, timeout: float, label: String) -> bool:
	var t := 0.0
	while not cond.call():
		await get_tree().physics_frame
		t += get_physics_process_delta_time() * Engine.time_scale
		if t > timeout:
			_check(false, "timeout: " + label)
			return false
	return true


func _check(ok: bool, label: String) -> void:
	log_lines.append(("OK   " if ok else "FAIL ") + label)
	if not ok:
		fails.append(label)


func _shot(name: String) -> void:
	var d = Game.dawn
	var extra := ""
	var s := scene()
	if s != null and s.name == "Run":
		var n := 0
		for e in s.enemies():
			if e.alive():
				n += 1
		extra = " wave=%d enemies=%d hp=%d" % [s.wave + 1, n, d.hp]
	log_lines.append("%s scene=%s dawn=%s fade=%.2f particles=%d%s" % [
		name, scene_name(), d.wpos.round(), Game.fade, Game.particles.size(), extra])
	if dir != "" and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir.path_join(name + ".png"))


func _finish() -> void:
	Input.action_release("attack")
	Input.action_release("dash")
	log_lines.append("stats runs=%d clears=%d deaths=%d min_hp_run1=%d" % [Game.runs, Game.clears, Game.deaths, min_hp])
	for l in log_lines:
		print("[autotest] ", l)
	print("[autotest] RESULT ", "PASS" if fails.is_empty() else "FAIL (%d)" % fails.size())
	Engine.time_scale = 1.0
	get_tree().quit(0 if fails.is_empty() else 1)
