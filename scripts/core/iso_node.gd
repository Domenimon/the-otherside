class_name IsoNode
extends Node2D
## Base para todo lo que se dibuja en el mundo iso.
## El nodo se coloca en la proyección de su punto de profundidad (y-sort),
## y dibuja en coordenadas proyectadas relativas a esa posición vía P().


func P(wx: float, wy: float, wz: float = 0.0) -> Vector2:
	return Iso.proj(wx, wy, wz) - position


func fill(pts: PackedVector2Array, col: Color) -> void:
	draw_colored_polygon(pts, col)


func proj_rect(r: Rect2, wz: float = 0.0) -> PackedVector2Array:
	return PackedVector2Array([
		P(r.position.x, r.position.y, wz), P(r.end.x, r.position.y, wz),
		P(r.end.x, r.end.y, wz), P(r.position.x, r.end.y, wz),
	])


func ellipse(c: Vector2, rx: float, ry: float, col: Color, rot: float = 0.0) -> void:
	draw_colored_polygon(Iso.ellipse_pts(c, rx, ry, rot), col)


func arc_fill(c: Vector2, r: float, a0: float, a1: float, col: Color) -> void:
	draw_colored_polygon(Iso.arc_pts(c, r, a0, a1), col)


func round_rect(r: Rect2, rad: float, col: Color) -> void:
	draw_rect(Rect2(r.position.x + rad, r.position.y, r.size.x - rad * 2, r.size.y), col)
	draw_rect(Rect2(r.position.x, r.position.y + rad, r.size.x, r.size.y - rad * 2), col)
	for c in [r.position + Vector2(rad, rad), Vector2(r.end.x - rad, r.position.y + rad),
			Vector2(r.position.x + rad, r.end.y - rad), r.end - Vector2(rad, rad)]:
		draw_circle(c, rad, col)


func tri(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([a, b, c]), col)


func quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([a, b, c, d]), col)


func line_round(a: Vector2, b: Vector2, col: Color, w: float) -> void:
	draw_line(a, b, col, w)
	draw_circle(a, w * 0.5, col)
	draw_circle(b, w * 0.5, col)


## Prisma iso genérico: cara sur (frente-izq), cara este (frente-der) y tapa.
func iso_box(r: Rect2, z: float, cL: Color, cR: Color, cT: Color) -> void:
	var b0 := P(r.position.x, r.position.y)
	var b1 := P(r.end.x, r.position.y)
	var b2 := P(r.end.x, r.end.y)
	var b3 := P(r.position.x, r.end.y)
	var up := Vector2(0, -z)
	quad(b3, b2, b2 + up, b3 + up, cL)
	quad(b1, b2, b2 + up, b1 + up, cR)
	quad(b0 + up, b1 + up, b2 + up, b3 + up, cT)


func shadow(rx: float, at: Vector2 = Vector2.ZERO) -> void:
	ellipse(at + Vector2(0, 1), rx, rx * 0.45, Color(0.078, 0.039, 0.118, 0.3))
