extends Node2D
## Capa de pantalla: viñeta suave, flash blanco del espejo y el hint de controles.

var _vignette: GradientTexture2D


func _ready() -> void:
	var size := get_viewport_rect().size
	var half := size.length() * 0.5
	var g := Gradient.new()
	g.set_offset(0, 0.45 * size.y / half)
	g.set_color(0, Color(0.024, 0.016, 0.07, 0.0))
	g.set_offset(1, 0.95 * size.y / half)
	g.set_color(1, Color(0.024, 0.016, 0.07, 0.4))
	_vignette = GradientTexture2D.new()
	_vignette.gradient = g
	_vignette.fill = GradientTexture2D.FILL_RADIAL
	_vignette.fill_from = Vector2(0.5, 0.5)
	_vignette.fill_to = Vector2(1.0, 0.5)
	_vignette.width = 256
	_vignette.height = 256


func _process(_dt: float) -> void:
	queue_redraw()


func _draw() -> void:
	var size := get_viewport_rect().size
	var half := size.length() * 0.5
	draw_texture_rect(_vignette, Rect2(size * 0.5 - Vector2(half, half), Vector2(half, half) * 2), false)
	if Game.mirror_flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.992, 0.984, 1.0, minf(1.0, Game.mirror_flash)))
	draw_string(ThemeDB.fallback_font, Vector2(12, size.y - 10), "WASD mover · click ataque · shift dash",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.604, 0.576, 0.753, 0.4))
