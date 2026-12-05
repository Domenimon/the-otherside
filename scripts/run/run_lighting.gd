extends IsoNode
## Luz del Reino: tinte frío general, glow cian de la roseta y de los pilares,
## y la luz del portal cuando aparece. Mezcla aditiva como en la casa.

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
	_add = Node2D.new()
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_add.material = mat
	_add.draw.connect(_draw_lights)
	add_child(_add)


func _process(_dt: float) -> void:
	_add.queue_redraw()


func _light(at: Vector2, radius: float, col: Color) -> void:
	_add.draw_texture_rect(_glow, Rect2(at - Vector2(radius, radius), Vector2(radius, radius) * 2), false, col)


func _draw_lights() -> void:
	var pulse := 0.5 + 0.5 * sin(Game.time * 1.4)
	var c := Arena.C
	_light(Iso.proj(c.x, c.y, 4), 170, Iso.alpha(Arena.THREAD, 0.06 + 0.03 * pulse))
	for p in Arena.PILLARS:
		_light(Iso.proj(p.x, p.y, Arena.PILLAR_Z + 4), 46, Iso.alpha(Arena.THREAD, 0.10 + 0.05 * pulse))
	var portal = get_parent().get_node_or_null("YSort/Portal")
	if portal != null:
		_light(Iso.proj(c.x, c.y, 24), 110 * portal.grow, Iso.alpha(Pal.CYAN, 0.22 + 0.1 * pulse))
	for door in get_tree().get_nodes_in_group("doors"):
		_light(Iso.proj(door.wpos.x, door.wpos.y, 26), 70 * door.grow, Iso.alpha(door.reward.color, 0.2 + 0.08 * pulse))
