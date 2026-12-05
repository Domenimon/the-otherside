class_name Iso
## Proyección isométrica 2:1 y utilidades.
## La lógica del juego vive en coordenadas de MUNDO top-down (x, y, z);
## solo el dibujo se proyecta. El canvas de Godot está en espacio iso,
## y la Camera2D sigue a Dawn en ese espacio.

const WALL_H := 30.0  # altura de pared en px de pantalla
const WAIN_H := 11.0  # altura del zócalo


static func proj(wx: float, wy: float, wz: float = 0.0) -> Vector2:
	return Vector2(wx - wy, (wx + wy) * 0.5 - wz)


static func unproj(p: Vector2) -> Vector2:
	return Vector2(p.y + p.x * 0.5, p.y - p.x * 0.5)


## Input de pantalla -> dirección de mundo (WASD natural en iso).
static func screen_dir_to_world(ix: float, iy: float) -> Vector2:
	var v := Vector2(iy + ix * 0.5, iy - ix * 0.5)
	return v.normalized() if v.length() > 0.0 else Vector2.ZERO


static func shade(c: Color, f: float) -> Color:
	return Color(clampf(c.r * f, 0.0, 1.0), clampf(c.g * f, 0.0, 1.0), clampf(c.b * f, 0.0, 1.0), c.a)


static func alpha(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, a)


static func ellipse_pts(c: Vector2, rx: float, ry: float, rot: float = 0.0, seg: int = 24) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var cr := cos(rot)
	var sr := sin(rot)
	for i in seg:
		var a := TAU * i / seg
		var ex := cos(a) * rx
		var ey := sin(a) * ry
		pts.append(c + Vector2(ex * cr - ey * sr, ex * sr + ey * cr))
	return pts


## Arco relleno (como ctx.arc + fill: cierra con la cuerda).
static func arc_pts(c: Vector2, r: float, a0: float, a1: float, seg: int = 16) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in seg + 1:
		var a := lerpf(a0, a1, float(i) / seg)
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts


static func overlaps(a: Rect2, b: Rect2) -> bool:
	return a.position.x < b.end.x and a.end.x > b.position.x \
		and a.position.y < b.end.y and a.end.y > b.position.y


static func feet_box(x: float, y: float, w: float, h: float) -> Rect2:
	return Rect2(x - w * 0.5, y - h, w, h)
