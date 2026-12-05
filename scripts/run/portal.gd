extends IsoNode
## Salida de la run: aparece al limpiar la última ola. Es el mismo espejo de
## la casa, de pie en medio del Reino. Tocarlo devuelve a Dawn a casa.

var wpos := Arena.C
var grow := 0.0


func _ready() -> void:
	position = Iso.proj(wpos.x, wpos.y)


func ready_to_touch() -> bool:
	return grow >= 1.0


func _process(dt: float) -> void:
	grow = minf(1.0, grow + dt * 1.2)
	queue_redraw()


func _draw() -> void:
	var g := ease(grow, 0.4)
	var pulse := 0.5 + 0.5 * sin(Game.time * 2.4)
	var mw := 22.0 * g
	var mh := 56.0 * g
	ellipse(Vector2(0, 2), 30 * g, 13 * g, Iso.alpha(Pal.CYAN, 0.12 + 0.08 * pulse))
	draw_rect(Rect2(-mw / 2 - 3, -mh - 6, mw + 6, mh + 8), Color("#171233"))
	draw_rect(Rect2(-mw / 2, -mh, mw, mh), Iso.alpha(Pal.CYAN, 0.65 + 0.3 * pulse))
	draw_rect(Rect2(-mw / 2 + 3, -mh + 6, 4 * g, maxf(0.0, mh - 18)), Iso.alpha(Pal.WHITE, 0.3 + 0.3 * pulse))
