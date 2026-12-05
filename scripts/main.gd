extends Node2D
## THE OTHERSIDE — hub del Acto 1 (port del prototipo JS v2.0).
## Dawn en la casa con Echo y Rose. Todo el arte es placeholder por código.
## Tocar el espejo cruza a The Otherside (scenes/run.tscn).
## «Ella entiende todo»

const WallChunk := preload("res://scripts/world/wall_chunk.gd")
const DoorPost := preload("res://scripts/world/door_post.gd")
const WallArt := preload("res://scripts/world/wall_art.gd")
const Furniture := preload("res://scripts/world/furniture.gd")

const CAM_FOLLOW := 4.0
## Al morir en la run, Dawn despierta junto a su cama (dormir = reinicio).
const SPAWN_BED := Vector2(165, 92)
## Al volver por el portal, aparece frente al espejo.
const SPAWN_MIRROR := Vector2(850, 318)

@onready var ysort: Node2D = $World/YSort
@onready var dawn: Node2D = $World/YSort/Dawn
@onready var camera: Camera2D = $Camera
@onready var sfx = $Sfx

var cam_w := Vector2(320, 230)  # la cámara sigue a Dawn en coordenadas de mundo
## El espejo solo se activa después de que Dawn sale de su zona (evita re-entrar al volver).
var mirror_armed := true


func _enter_tree() -> void:
	Game.reset()
	Game.in_run = false
	Game.register_input()


func _ready() -> void:
	for c in HouseData.wall_chunks():
		var n := WallChunk.new()
		n.setup(c.r, c.cold)
		ysort.add_child(n)
	for r in HouseData.door_posts():
		var n := DoorPost.new()
		n.setup(r)
		ysort.add_child(n)
	for a in HouseData.wall_art():
		var n := WallArt.new()
		n.setup(a)
		ysort.add_child(n)
	for f in HouseData.FURNITURE:
		if f.type == "mirror":
			continue  # el espejo es su propio nodo en la escena
		var n := Furniture.new()
		n.setup(f)
		ysort.add_child(n)

	match Game.spawn_at:
		"bed":
			dawn.wpos = SPAWN_BED
			dawn.squash = 1.0
		"mirror":
			dawn.wpos = SPAWN_MIRROR
			mirror_armed = false
	Game.spawn_at = "start"
	cam_w = dawn.wpos
	dawn.position = Iso.proj(dawn.wpos.x, dawn.wpos.y)
	camera.position = Iso.proj(cam_w.x, cam_w.y)
	if "--autotest" in OS.get_cmdline_user_args() and not has_node("/root/Autotest"):
		var t := preload("res://scripts/debug/autotest.gd").new()
		t.name = "Autotest"
		get_tree().root.add_child.call_deferred(t)


func _physics_process(dt: float) -> void:
	Game.time += dt
	Game.mouse_world = Iso.unproj(get_global_mouse_position())
	Game.mirror_pulse = 0.5 + 0.5 * sin(Game.time * 2.4)
	Game.mirror_flash = maxf(0.0, Game.mirror_flash - dt * 1.6)

	# el espejo: tocarlo = flash blanco y Dawn cruza a The Otherside
	var touching := Iso.overlaps(Iso.feet_box(dawn.wpos.x, dawn.wpos.y, dawn.BW, dawn.BH),
		HouseData.MIRROR_RECT.grow(8))
	if not touching:
		mirror_armed = true
	elif mirror_armed and not Game.transitioning():
		mirror_armed = false
		Game.mirror_flash = 1.0
		Game.runs += 1
		Game.start_run()
		sfx.flash()
		Game.transition(Game.RUN_SCENE, Pal.WHITE)

	# el ambiente baja y entra el shimmer cian al acercarse al espejo
	var d: float = dawn.wpos.distance_to(HouseData.MIRROR_C)
	sfx.set_mirror_proximity(clampf(1.0 - d / 300.0, 0.0, 1.0))


func _process(dt: float) -> void:
	Game.process_fade(get_tree(), dt)
	cam_w += (dawn.wpos - cam_w) * (1.0 - exp(-CAM_FOLLOW * dt))
	camera.position = Iso.proj(cam_w.x, cam_w.y).round()
