extends Node2D
## THE OTHERSIDE — un cuarto de la run (placeholder jugable).
## La run es una secuencia de cuartos (Game.ROOMS: 1-1, 1-2, 1-3). Cada cuarto
## tiene sus olas; al limpiarlo aparecen dos puertas con recompensas distintas
## y Dawn cruza la que quiere (la puerta también decide el bioma del siguiente).
## En el último cuarto aparece el espejo de regreso. Si cae, despierta en su cama.

const Block := preload("res://scripts/run/arena_block.gd")
const Enemy := preload("res://scripts/run/enemy.gd")
const Portal := preload("res://scripts/run/portal.gd")
const Door := preload("res://scripts/run/reward_door.gd")

const CAM_FOLLOW := 5.0
## Olas por cuarto (mismo orden que Game.ROOMS): [tipo, cantidad] por grupo.
## Dificultad de prueba, sube por cuarto.
const ROOM_WAVES := [
	[[["chaser", 3]], [["charger", 2], ["chaser", 2]]],
	[[["chaser", 4]], [["charger", 2], ["chaser", 3]]],
	[[["charger", 2], ["chaser", 3]], [["charger", 3], ["chaser", 4]]],
]

@onready var ysort: Node2D = $World/YSort
@onready var physics: Node2D = $World/Physics
@onready var dawn: Node2D = $World/YSort/Dawn
@onready var camera: Camera2D = $Camera
@onready var sfx = $Sfx

var cam_w := Arena.DAWN_START
var wave := -1
var between_t := 1.4   # pausa antes de cada ola
var dead_t := 0.0
var portal: Node2D
var doors: Array = []
var finished := false
var waves: Array = []


func _enter_tree() -> void:
	Game.reset()
	Game.in_run = true
	Game.register_input()
	Arena.apply_biome(Game.biome)
	waves = ROOM_WAVES[mini(Game.run_room, ROOM_WAVES.size() - 1)]


func _ready() -> void:
	Game.physics_root = physics
	# paredes y pilares sólidos (capa 1)
	for r in Arena.solids():
		var sb := StaticBody2D.new()
		sb.collision_layer = 1
		sb.collision_mask = 0
		var cs := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		cs.shape = sh
		sb.position = r.get_center()
		sb.add_child(cs)
		physics.add_child(sb)
	# pilares visibles + borde trasero en tramos (para que el y-sort los ordene bien)
	for p in Arena.PILLARS:
		var b := Block.new()
		b.setup(Arena.pillar_rect(p), Arena.PILLAR_Z, true)
		ysort.add_child(b)
	var r := Arena.R
	var seg := 40.0
	var x := r.position.x
	while x < r.end.x:
		var b := Block.new()
		b.setup(Rect2(x, r.position.y - 10, seg, 10), Arena.RIM_Z, false)
		ysort.add_child(b)
		x += seg
	var y := r.position.y
	while y < r.end.y:
		var b := Block.new()
		b.setup(Rect2(r.position.x - 10, y, 10, seg), Arena.RIM_Z, false)
		ysort.add_child(b)
		y += seg

	# Dawn con cuerpo físico (capa 2, choca solo con paredes: el dash atraviesa enemigos)
	var db := CharacterBody2D.new()
	db.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	db.collision_layer = 2
	db.collision_mask = 1
	var cs := CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = 6.0
	cs.shape = sh
	db.add_child(cs)
	physics.add_child(db)
	dawn.body = db
	dawn.wpos = Arena.DAWN_START
	db.position = dawn.wpos
	dawn.position = Iso.proj(dawn.wpos.x, dawn.wpos.y)
	camera.position = Iso.proj(cam_w.x, cam_w.y)
	sfx.set_mirror_proximity(0.45)  # el shimmer del espejo sigue sonando adentro
	Game.say(Game.room_name(), 1.2)


func enemies() -> Array:
	return get_tree().get_nodes_in_group("enemies")


func _physics_process(dt: float) -> void:
	Game.time += dt
	Game.mouse_world = Iso.unproj(get_global_mouse_position())

	if dawn.dead:
		dead_t += dt
		if dead_t > 1.3 and not Game.transitioning():
			Game.deaths += 1
			Game.spawn_at = "bed"
			Game.run_hp = Game.run_max_hp
			Game.transition(Game.HOUSE_SCENE, Color.BLACK)
		return

	if not doors.is_empty():
		if finished:
			return
		for door in doors:
			if door.ready_to_touch() and dawn.wpos.distance_to(door.wpos) < 20.0:
				_take_door(door)
				return
		return

	if portal != null:
		if portal.ready_to_touch() and not finished and dawn.wpos.distance_to(portal.wpos) < 22.0:
			finished = true
			Game.clears += 1
			Game.spawn_at = "mirror"
			Game.mirror_flash = 1.0
			sfx.flash()
			Game.transition(Game.HOUSE_SCENE, Pal.WHITE)
		return

	var alive := 0
	for e in enemies():
		if e.alive():
			alive += 1
	if alive > 0:
		return
	between_t -= dt
	if between_t > 0.0:
		return
	wave += 1
	if wave < waves.size():
		_spawn_wave(wave)
		between_t = 1.2
	elif Game.last_room():
		portal = Portal.new()
		portal.name = "Portal"
		ysort.add_child(portal)
		sfx.portal()
		Game.say("EL ESPEJO", 2.0)
	else:
		_spawn_doors()


## Dos puertas con recompensas de tipos distintos y biomas distintos al actual.
func _spawn_doors() -> void:
	var rewards := Rewards.roll(2)
	var biomes := range(Arena.BIOMES.size())
	biomes.erase(Game.biome)
	biomes.shuffle()
	for i in rewards.size():
		var door := Door.new()
		door.setup(Arena.DOORS[i], rewards[i], biomes[i % biomes.size()])
		ysort.add_child(door)
		doors.append(door)
	sfx.doors()
	Game.say("ELIGE", 1.6)


func _take_door(door) -> void:
	finished = true
	Game.run_hp = dawn.hp
	Rewards.apply(door.reward)
	Game.biome = door.biome
	Game.run_room += 1
	sfx.reward()
	Game.say(door.reward.text, 1.4)
	Game.burst(door.wpos, 20, 24, door.reward.color, 140, 0.6)
	for other in doors:
		if other != door:
			other.queue_free()
	Game.transition(Game.RUN_SCENE, door.reward.color)


func _spawn_wave(i: int) -> void:
	Game.say("OLA %d / %d" % [i + 1, waves.size()])
	sfx.spawn_cue()
	var pts := Arena.spawn_points()
	# lejos de Dawn primero
	pts.sort_custom(func(a, b): return a.distance_to(dawn.wpos) > b.distance_to(dawn.wpos))
	var n := 0
	for group in waves[i]:
		for k in group[1]:
			var e := Enemy.new()
			e.setup(group[0], pts[n % pts.size()])
			e.add_to_group("enemies")
			ysort.add_child(e)
			n += 1


func _process(dt: float) -> void:
	Game.process_fade(get_tree(), dt)
	cam_w += (dawn.wpos - cam_w) * (1.0 - exp(-CAM_FOLLOW * dt))
	Game.shake = maxf(0.0, Game.shake - dt * 30.0)
	var off := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * Game.shake
	camera.position = (Iso.proj(cam_w.x, cam_w.y) + off).round()
