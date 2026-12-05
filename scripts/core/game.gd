class_name Game
## Estado compartido del hub (reloj, espejo, partículas, referencias).

static var time := 0.0
static var mirror_pulse := 0.0
static var mirror_flash := 0.0
static var particles: Array[Dictionary] = []
static var dawn: Node2D
static var sfx: Node
static var mouse_world := Vector2.ZERO


static func reset() -> void:
	time = 0.0
	mirror_pulse = 0.0
	mirror_flash = 0.0
	particles.clear()


static func spawn(p: Dictionary) -> void:
	particles.append(p)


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
