extends IsoNode
## Luz del Acto 1: tinte dorado por cuarto, cuarto de los papás frío y oscuro,
## y luces aditivas (lámpara, estufa, espejo cian, fuga de luz por la puerta).

var _glow: GradientTexture2D
var _add: Node2D


func _ready() -> void:
	_glow = GradientTexture2D.new()
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	_glow.gradient = g
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(1.0, 0.5)
	_glow.width = 128
	_glow.height = 128
	# capa hija con mezcla aditiva para las luces
	_add = Node2D.new()
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_add.material = mat
	_add.draw.connect(_draw_lights)
	add_child(_add)


func _process(_dt: float) -> void:
	_add.queue_redraw()


func _draw() -> void:
	var warm := Color(1.0, 0.647, 0.275, 0.13)
	for key in HouseData.ROOMS:
		var room: Dictionary = HouseData.ROOMS[key]
		if room.warm:
			fill(proj_rect(room.r), warm)
	# cuarto de los papás: el polígono sube para cubrir sus paredes
	var pts := proj_rect(HouseData.ROOMS.parents.r)
	pts[0].y -= Iso.WALL_H + 14
	pts[1].y -= Iso.WALL_H + 14
	fill(pts, Color(0.102, 0.137, 0.251, 0.42))


func _light(at: Vector2, radius: float, col: Color) -> void:
	_add.draw_texture_rect(_glow, Rect2(at - Vector2(radius, radius), Vector2(radius, radius) * 2), false, col)


func _draw_lights() -> void:
	var pulse := Game.mirror_pulse
	_light(Iso.proj(865, 56, 24), 80, Color(1.0, 0.807, 0.478, 0.18))   # lámpara del living
	_light(Iso.proj(586, 171, 10), 65, Color(1.0, 0.62, 0.36, 0.12))    # estufa de Rose
	var m := HouseData.MIRROR_C
	_light(Iso.proj(m.x, m.y, 22), 90, Iso.alpha(Pal.CYAN, 0.15 + 0.10 * pulse))  # el espejo
	_light(Iso.proj(460, 314, 8), 55, Iso.alpha(Pal.CYAN, 0.05 + 0.04 * pulse))   # fuga por la puerta
