extends Node
## Recorrido automático para verificar el port sin intervención:
##   Godot --path . -- --autotest [--shots=/ruta/carpeta]
## Mueve a Dawn por los puntos clave, guarda capturas y sale.

var dir := ""
var t := 0.0
var step := 0
var log_lines: PackedStringArray = []

# [segundo, acción]
var plan := [
	[0.6, "shot:01-inicio"],
	[0.7, "attack"],
	[0.75, "shot:02-ataque"],
	[0.9, "release"],
	[1.0, "goto:330,300"],
	[1.05, "walk:0,1"],
	[1.6, "walk:stop"],
	[2.2, "shot:03-echo-sigue"],
	[2.3, "dash"],
	[2.35, "shot:04-dash"],
	[2.5, "release"],
	[3.0, "goto:586,240"],
	[3.6, "shot:05-rose-corazon"],
	[3.8, "goto:840,318"],
	[4.4, "shot:06-espejo"],
	[4.5, "goto:870,318"],
	[4.55, "shot:07-flash"],
	[5.0, "goto:180,140"],
	[5.6, "shot:08-juguetes"],
	[5.7, "quit"],
]


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			dir = a.trim_prefix("--shots=")
	if dir != "":
		DirAccess.make_dir_recursive_absolute(dir)


func _physics_process(dt: float) -> void:
	t += dt
	while step < plan.size() and t >= plan[step][0]:
		_run(plan[step][1])
		step += 1


func _run(cmd: String) -> void:
	var dawn = Game.dawn
	var echo = get_tree().current_scene.get_node("World/YSort/Echo")
	var rose = get_tree().current_scene.get_node("World/YSort/Rose")
	if cmd.begins_with("shot:"):
		var name := cmd.trim_prefix("shot:")
		log_lines.append("%s dawn=%s echo_sleep=%s echo=%s rose_heart=%.2f flash=%.2f particles=%d" % [
			name, dawn.wpos.round(), echo.sleeping, echo.wpos.round(), rose.heart_a, Game.mirror_flash, Game.particles.size()])
		if dir != "":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(dir.path_join(name + ".png"))
	elif cmd.begins_with("goto:"):
		var xy := cmd.trim_prefix("goto:").split(",")
		dawn.wpos = Vector2(float(xy[0]), float(xy[1]))
		dawn.vel = Vector2.ZERO
	elif cmd.begins_with("walk:"):
		var w := cmd.trim_prefix("walk:")
		dawn.scripted_input = null if w == "stop" else Vector2(float(w.split(",")[0]), float(w.split(",")[1]))
	elif cmd == "attack":
		Input.action_press("attack")
	elif cmd == "dash":
		Input.action_press("dash")
	elif cmd == "release":
		Input.action_release("attack")
		Input.action_release("dash")
	elif cmd == "quit":
		for l in log_lines:
			print("[autotest] ", l)
		get_tree().quit()
