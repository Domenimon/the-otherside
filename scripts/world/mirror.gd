extends IsoNode
## El espejo de cuerpo entero: billboard vertical con glow cian pulsante.
## La única luz fría de la casa. Tocarlo = flash blanco y Dawn cruza a The Otherside.

const MW := 22.0
const MH := 56.0
var r := HouseData.MIRROR_RECT


func _ready() -> void:
	position = Iso.proj(r.end.x, r.end.y)


func _process(_dt: float) -> void:
	queue_redraw()


func _draw() -> void:
	var pulse := Game.mirror_pulse
	var p := P(r.position.x + r.size.x * 0.5, r.end.y)
	# charco de luz cian en el piso
	ellipse(p + Vector2(-8, 2), 34, 15, Iso.alpha(Pal.CYAN, 0.10 + 0.06 * pulse))
	# marco oscuro con remate
	draw_rect(Rect2(p.x - MW / 2 - 3, p.y - MH - 6, MW + 6, MH + 8), Color("#171233"))
	draw_rect(Rect2(p.x - MW / 2 - 1, p.y - MH - 4, MW + 2, 3), Color("#241d3f"))
	# vidrio cian pulsante
	draw_rect(Rect2(p.x - MW / 2, p.y - MH, MW, MH), Iso.alpha(Pal.CYAN, 0.65 + 0.3 * pulse))
	# brillo interior
	var glint := Color("#fdfbff")
	draw_rect(Rect2(p.x - MW / 2 + 3, p.y - MH + 6, 4, MH - 18), Iso.alpha(glint, 0.3 + 0.3 * pulse))
	draw_rect(Rect2(p.x + MW / 2 - 7, p.y - MH + 12, 3, MH - 30), Iso.alpha(glint, 0.15 + 0.2 * pulse))
