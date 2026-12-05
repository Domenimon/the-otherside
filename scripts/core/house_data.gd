class_name HouseData
## Layout de la casa del Acto 1 en coordenadas de MUNDO (top-down).
## Portado 1:1 del prototipo JS v2.0.

const ROOMS := {
	"dawn":    {"r": Rect2(46, 36, 408, 218),  "floor": Color("#f2e2bd"), "wood": false, "warm": true},
	"living":  {"r": Rect2(466, 36, 448, 108), "floor": Color("#d98a42"), "wood": true,  "warm": true},
	"kitchen": {"r": Rect2(466, 156, 448, 98), "floor": Color("#ecd2a4"), "wood": false, "warm": true},
	"family":  {"r": Rect2(46, 266, 168, 118), "floor": Color("#c97c3a"), "wood": true,  "warm": true},
	"hall":    {"r": Rect2(226, 266, 228, 118),"floor": Color("#d98a42"), "wood": true,  "warm": true},
	"parents": {"r": Rect2(466, 266, 448, 118),"floor": Color("#39445e"), "wood": false, "warm": false},
	"dining":  {"r": Rect2(226, 396, 228, 108),"floor": Color("#c97c3a"), "wood": true,  "warm": true},
	"grandma": {"r": Rect2(466, 396, 448, 108),"floor": Color("#d08040"), "wood": true,  "warm": true},
}

const DOORS := [
	{"r": Rect2(300, 254, 52, 12), "floor": Color("#d98a42")}, # Dawn <-> Hall
	{"r": Rect2(454, 180, 12, 52), "floor": Color("#ecd2a4")}, # Dawn <-> Kitchen
	{"r": Rect2(454, 288, 12, 52), "floor": Color("#39445e")}, # Hall <-> Parents
	{"r": Rect2(454, 414, 12, 52), "floor": Color("#d08040")}, # Dining <-> Grandma
	{"r": Rect2(660, 144, 52, 12), "floor": Color("#ecd2a4")}, # Living <-> Kitchen
	{"r": Rect2(214, 300, 12, 52), "floor": Color("#d98a42")}, # Family <-> Hall
	{"r": Rect2(300, 384, 52, 12), "floor": Color("#c97c3a")}, # Hall <-> Dining
]

const WALLS := [
	Rect2(34, 24, 892, 12),
	Rect2(914, 24, 12, 492),
	Rect2(214, 504, 712, 12),
	Rect2(34, 24, 12, 372),
	Rect2(214, 384, 12, 132),
	Rect2(454, 24, 12, 156),
	Rect2(454, 232, 12, 56),
	Rect2(454, 340, 12, 74),
	Rect2(454, 466, 12, 50),
	Rect2(34, 254, 266, 12),
	Rect2(352, 254, 574, 12),
	Rect2(454, 144, 206, 12),
	Rect2(712, 144, 214, 12),
	Rect2(214, 254, 12, 46),
	Rect2(214, 352, 12, 44),
	Rect2(34, 384, 266, 12),
	Rect2(352, 384, 574, 12),
]

## Tapetes (decor plano, sin colisión)
const RUGS := [
	{"type": "ellipse", "c": Vector2(130, 352), "rx": 44.0, "ry": 20.0, "color": Color("#a04432"), "ring": Color(1.0, 0.807, 0.478, 0.45)},
	{"type": "rect", "r": Rect2(545, 68, 170, 64), "color": Color("#6b7a3f")},
	{"type": "rect", "r": Rect2(252, 412, 176, 76), "color": Color("#75823f")},
]

## Muebles (prismas iso; todos colisionan). z = altura en px de pantalla.
const FURNITURE := [
	# Cuarto de Dawn
	{"r": Rect2(60, 50, 88, 52), "z": 14, "type": "bedDawn"},
	{"r": Rect2(200, 40, 110, 14), "z": 22, "type": "shelf"},
	{"r": Rect2(400, 50, 40, 26), "z": 12, "type": "toybox"},
	{"r": Rect2(50, 110, 16, 74), "z": 26, "type": "bookshelf"},
	{"r": Rect2(74, 196, 24, 16), "z": 14, "type": "rockinghorse"},
	# Living
	{"r": Rect2(560, 64, 66, 36), "z": 16, "type": "armchair"},
	{"r": Rect2(700, 70, 26, 20), "z": 8, "type": "yarnBasket"},
	{"r": Rect2(856, 48, 18, 16), "z": 30, "type": "lamp"},
	# Cocina
	{"r": Rect2(470, 158, 84, 20), "z": 18, "type": "cabinet"},
	{"r": Rect2(560, 158, 52, 26), "z": 18, "type": "stove"},
	{"r": Rect2(730, 158, 90, 22), "z": 16, "type": "counter"},
	{"r": Rect2(860, 158, 36, 30), "z": 34, "type": "fridge"},
	# Family room
	{"r": Rect2(60, 296, 72, 30), "z": 14, "type": "sofa"},
	{"r": Rect2(168, 276, 24, 18), "z": 20, "type": "radio"},
	{"r": Rect2(108, 340, 42, 18), "z": 10, "type": "coffeeTable"},
	# Cuarto de los papás
	{"r": Rect2(500, 290, 96, 58), "z": 14, "type": "bedParents"},
	{"r": Rect2(660, 272, 64, 18), "z": 16, "type": "dresser"},
	{"r": Rect2(884, 296, 14, 44), "z": 0, "type": "mirror"}, # billboard, no prisma
	# Comedor
	{"r": Rect2(290, 426, 104, 44), "z": 14, "type": "table"},
	{"r": Rect2(262, 434, 18, 22), "z": 12, "type": "chair"},
	{"r": Rect2(402, 434, 18, 22), "z": 12, "type": "chair"},
	# Cuarto de Rose
	{"r": Rect2(500, 420, 84, 60), "z": 14, "type": "bedQuilt"},
	{"r": Rect2(610, 430, 26, 22), "z": 12, "type": "teaTable"},
]

const MIRROR_RECT := Rect2(884, 296, 14, 44)
const MIRROR_C := Vector2(891, 318)

const TOY_COLORS := [
	Color("#ff4f9a"), Color("#3fe0d8"), Color("#ffce7a"),
	Color("#9d8cff"), Color("#e57a90"), Color("#7fd05a"),
]

const STOVE_STEAM := Vector2(596, 170)


## Marcos de puerta: postes de madera a los lados de cada vano.
static func door_posts() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for d in DOORS:
		var r: Rect2 = d.r
		if r.size.x > r.size.y:
			out.append(Rect2(r.position.x - 6, r.position.y, 6, r.size.y))
			out.append(Rect2(r.end.x, r.position.y, 6, r.size.y))
		else:
			out.append(Rect2(r.position.x, r.position.y - 6, r.size.x, 6))
			out.append(Rect2(r.position.x, r.end.y, r.size.x, 6))
	return out


## ¿La pared toca el cuarto de los papás? (paleta fría)
static func is_cold_wall(w: Rect2) -> bool:
	var p: Rect2 = ROOMS.parents.r
	return w.position.x < p.end.x + 14 and w.end.x > p.position.x - 14 \
		and w.position.y < p.end.y + 14 and w.end.y > p.position.y - 14


## Paredes en trozos <= 44 px para que el sort por profundidad sea local.
static func wall_chunks() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for w: Rect2 in WALLS:
		var cold := is_cold_wall(w)
		if w.size.x >= w.size.y:
			var x := w.position.x
			while x < w.end.x:
				out.append({"r": Rect2(x, w.position.y, minf(44, w.end.x - x), w.size.y), "cold": cold})
				x += 44
		else:
			var y := w.position.y
			while y < w.end.y:
				out.append({"r": Rect2(w.position.x, y, w.size.x, minf(44, w.end.y - y)), "cold": cold})
				y += 44
	return out


## Decoración de pared (billboards sobre la cara sur de las paredes norte).
static func wall_art() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for ax in [160, 182, 320, 350, 380, 428]:
		out.append({"x": float(ax), "y": 36.0, "type": "drawing"})  # dibujos de Dawn
	out.append({"x": 690.0, "y": 36.0, "type": "window"})            # ventana del living
	for ax in [242, 258, 274]:
		out.append({"x": float(ax), "y": 396.0, "type": "photo"})    # fotos familiares
	out.append({"x": 700.0, "y": 396.0, "type": "painting"})         # cuadro de Rose
	return out


## Juguetes: filas PERFECTAMENTE rectas (el rasgo más importante del ambiente).
static func toys() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r in 3:
		for c in 6:
			out.append({"x": 150.0 + c * 26, "y": 156.0 + r * 26, "color": TOY_COLORS[(r + c) % 6]})
	return out


static var _solids: Array[Rect2] = []

static func solids() -> Array[Rect2]:
	if _solids.is_empty():
		for w: Rect2 in WALLS:
			_solids.append(w)
		for f in FURNITURE:
			_solids.append(f.r)
	return _solids


## Movimiento AABB por eje contra paredes y muebles (pies = caja bw x bh).
static func move_axis(x: float, y: float, dx: float, dy: float, bw: float, bh: float) -> Vector2:
	var nx := x + dx
	var ny := y + dy
	var box := Iso.feet_box(nx, ny, bw, bh)
	for s in solids():
		if not Iso.overlaps(box, s):
			continue
		if dx > 0:
			nx = s.position.x - bw * 0.5
		elif dx < 0:
			nx = s.end.x + bw * 0.5
		if dy > 0:
			ny = s.position.y
		elif dy < 0:
			ny = s.end.y + bh
		box = Iso.feet_box(nx, ny, bw, bh)
	return Vector2(nx, ny)
