class_name Game
## Estado compartido entre escenas (reloj, espejo, partículas, transiciones, referencias).

const HOUSE_SCENE := "res://scenes/main.tscn"
const RUN_SCENE := "res://scenes/run.tscn"

static var time := 0.0
static var mirror_pulse := 0.0
static var mirror_flash := 0.0
static var particles: Array[Dictionary] = []
static var dawn: Node2D
static var sfx: Node
static var mouse_world := Vector2.ZERO

# --- transiciones entre la casa y The Otherside ---
## Alpha del velo de pantalla (0 = nada, 1 = cubierto). Sobrevive al cambio de escena.
static var fade := 0.0
static var fade_color := Color.BLACK
static var pending_scene := ""
## Dónde aparece Dawn al volver a la casa: "start", "bed" (murió) o "mirror" (ganó).
static var spawn_at := "start"
static var runs := 0       # runs empezadas
static var deaths := 0
static var clears := 0

# --- run ---
static var in_run := false
static var shake := 0.0    # intensidad de sacudida de cámara (px)
static var banner := ""    # texto grande de pantalla (p. ej. la ola)
static var banner_t := 0.0
## Contenedor (invisible) de los cuerpos físicos de la run, en coordenadas de mundo.
static var physics_root: Node2D


static func reset() -> void:
	time = 0.0
	mirror_pulse = 0.0
	mirror_flash = 0.0
	shake = 0.0
	banner = ""
	banner_t = 0.0
	particles.clear()
	physics_root = null


static func spawn(p: Dictionary) -> void:
	particles.append(p)


## Ráfaga de partículas tipo chispa.
static func burst(at: Vector2, z: float, n: int, color: Color, speed: float, life := 0.35, size := 2.0) -> void:
	for i in n:
		var a := randf() * TAU
		var s := speed * (0.5 + randf() * 0.7)
		spawn({"p": at, "z": z, "v": Vector2.from_angle(a) * s, "vz": 20.0 + randf() * 40.0,
			"life": life, "max": life, "color": color, "size": size, "type": "spark"})


## Pide un cambio de escena con fundido. La escena actual llama a process_fade() cada frame.
static func transition(scene: String, color: Color) -> void:
	if pending_scene != "":
		return
	pending_scene = scene
	fade_color = color


static func transitioning() -> bool:
	return pending_scene != ""


## Sube el velo hasta cubrir y cambia de escena; en la escena nueva lo baja.
static func process_fade(tree: SceneTree, dt: float) -> void:
	if pending_scene != "":
		fade = minf(1.0, fade + dt * 2.2)
		if fade >= 1.0:
			var s := pending_scene
			pending_scene = ""
			tree.change_scene_to_file(s)
	else:
		fade = maxf(0.0, fade - dt * 1.6)


static func say(text: String, secs := 1.6) -> void:
	banner = text
	banner_t = secs


## Acciones de input (se registran por código para que el proyecto sea autocontenido).
static func register_input() -> void:
	_action("move_left", [KEY_A, KEY_LEFT])
	_action("move_right", [KEY_D, KEY_RIGHT])
	_action("move_up", [KEY_W, KEY_UP])
	_action("move_down", [KEY_S, KEY_DOWN])
	_action("dash", [KEY_SHIFT])
	if not InputMap.has_action("attack"):
		InputMap.add_action("attack")
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event("attack", mb)


static func _action(name: String, keys: Array) -> void:
	if InputMap.has_action(name):
		return
	InputMap.add_action(name)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(name, ev)
