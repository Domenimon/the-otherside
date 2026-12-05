extends Node2D
## Fondo de noche con estrellas fijas en espacio de pantalla.

var stars: Array[Dictionary] = []


func _ready() -> void:
	var seed := 7
	var size := get_viewport_rect().size
	for i in 70:
		seed = (seed * 16807) % 2147483647
		var x := float(seed) / 2147483647.0 * size.x
		seed = (seed * 16807) % 2147483647
		var y := float(seed) / 2147483647.0 * size.y
		seed = (seed * 16807) % 2147483647
		stars.append({"p": Vector2(floorf(x), floorf(y)), "a": 0.12 + float(seed) / 2147483647.0 * 0.3})


func _process(_dt: float) -> void:
	queue_redraw()


func _draw() -> void:
	draw_rect(get_viewport_rect(), Pal.NIGHT)
	var c := Color("#cfc4ff")
	for s in stars:
		var a: float = s.a * (0.7 + 0.3 * sin(Game.time * 1.3 + s.p.x))
		draw_rect(Rect2(s.p, Vector2.ONE), Iso.alpha(c, a))
