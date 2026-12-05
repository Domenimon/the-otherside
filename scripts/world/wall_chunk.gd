extends IsoNode
## Trozo de pared dos tonos: zócalo de madera abajo + crema arriba + remate oscuro.

var r: Rect2
var cold := false


func setup(rect: Rect2, is_cold: bool) -> void:
	r = rect
	cold = is_cold
	position = Iso.proj(r.end.x, r.end.y)  # profundidad = esquina frontal


func _draw() -> void:
	var wL := Pal.WAIN_L_COLD if cold else Pal.WAIN_L
	var wR := Pal.WAIN_R_COLD if cold else Pal.WAIN_R
	var cL := Pal.WALL_L_COLD if cold else Pal.WALL_L
	var cR := Pal.WALL_R_COLD if cold else Pal.WALL_R
	var cT := Pal.WALL_TOP_COLD if cold else Pal.WALL_TOP
	var b0 := P(r.position.x, r.position.y)
	var b1 := P(r.end.x, r.position.y)
	var b2 := P(r.end.x, r.end.y)
	var b3 := P(r.position.x, r.end.y)
	_band(b3, b2, 0, Iso.WAIN_H, wL)        # cara sur: zócalo
	_band(b3, b2, Iso.WAIN_H, Iso.WALL_H, cL)  # cara sur: crema
	_band(b2, b1, 0, Iso.WAIN_H, wR)        # cara este
	_band(b2, b1, Iso.WAIN_H, Iso.WALL_H, cR)
	var up := Vector2(0, -Iso.WALL_H)
	quad(b0 + up, b1 + up, b2 + up, b3 + up, cT)


func _band(p: Vector2, q: Vector2, y0: float, y1: float, col: Color) -> void:
	quad(p - Vector2(0, y0), q - Vector2(0, y0), q - Vector2(0, y1), p - Vector2(0, y1), col)
