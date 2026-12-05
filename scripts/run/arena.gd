class_name Arena
## Layout del primer cuarto de The Otherside, en coordenadas de MUNDO.
## El Reino es patrones, simetrías y reglas claras (biblia §5): una sala
## cuadrada con cuatro pilares simétricos y una roseta tejida al centro.
## Placeholder de bioma: el mapa emocional de biomas sigue pendiente.

const R := Rect2(40, 40, 440, 440)
const C := Vector2(260, 260)
const TILE := 40.0
const PILLAR := 28.0
const PILLAR_Z := 44.0
const RIM_Z := 16.0
const DAWN_START := Vector2(260, 430)

## Puertas de salida (elección de recompensa): una en cada pared del fondo.
const DOORS := [Vector2(56, 230), Vector2(230, 56)]

## Biomas PLACEHOLDER: cambian paleta y disposición de pilares entre cuartos.
## La puerta que elige Dawn decide el bioma del siguiente cuarto.
## [CONFIRMAR] el mapa emocional de biomas (biblia §5) los reemplaza.
const BIOMES := [
	{"name": "ÍNDIGO", "floor_a": "#1c1a3c", "floor_b": "#221f48", "thread": "#3fe0d8",
		"rim_l": "#2a2656", "rim_r": "#211e47", "rim_top": "#3b357a", "layout": "corners"},
	{"name": "CIRUELA", "floor_a": "#2b1735", "floor_b": "#331c3f", "thread": "#ff7ac0",
		"rim_l": "#43234f", "rim_r": "#361c41", "rim_top": "#5e3170", "layout": "diamond"},
	{"name": "MAREA", "floor_a": "#10263a", "floor_b": "#142d44", "thread": "#7ee8a8",
		"rim_l": "#1c3a55", "rim_r": "#163047", "rim_top": "#285476", "layout": "pair"},
	{"name": "BRASA", "floor_a": "#2e1c1c", "floor_b": "#372222", "thread": "#ffb45a",
		"rim_l": "#4a2b28", "rim_r": "#3c2321", "rim_top": "#64392f", "layout": "ring"},
]
const LAYOUTS := {
	"corners": [Vector2(150, 150), Vector2(370, 150), Vector2(150, 370), Vector2(370, 370)],
	"diamond": [Vector2(260, 130), Vector2(390, 260), Vector2(260, 390), Vector2(130, 260)],
	"pair": [Vector2(180, 340), Vector2(340, 180)],
	"ring": [Vector2(165, 165), Vector2(355, 165), Vector2(165, 355), Vector2(355, 355),
		Vector2(260, 175)],
}

static var PILLARS: Array = LAYOUTS.corners
static var FLOOR_A := Color("#1c1a3c")
static var FLOOR_B := Color("#221f48")
static var THREAD := Color("#3fe0d8")      # hilo del tejido
static var RIM_L := Color("#2a2656")
static var RIM_R := Color("#211e47")
static var RIM_TOP := Color("#3b357a")


static func apply_biome(i: int) -> void:
	var b: Dictionary = BIOMES[i % BIOMES.size()]
	FLOOR_A = Color(b.floor_a)
	FLOOR_B = Color(b.floor_b)
	THREAD = Color(b.thread)
	RIM_L = Color(b.rim_l)
	RIM_R = Color(b.rim_r)
	RIM_TOP = Color(b.rim_top)
	PILLARS = LAYOUTS[b.layout]


static func biome_color(i: int) -> Color:
	return Color(BIOMES[i % BIOMES.size()].thread)


static func pillar_rect(c: Vector2) -> Rect2:
	return Rect2(c - Vector2(PILLAR, PILLAR) * 0.5, Vector2(PILLAR, PILLAR))


## Puntos de aparición: anillo simétrico de 8 alrededor del centro, lejos de los pilares.
static func spawn_points() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for k in 8:
		var p := C + Vector2.from_angle(TAU * k / 8.0 + PI / 8.0) * 150.0
		for q in PILLARS:
			if p.distance_to(q) < PILLAR + 12.0:
				p = C + (p - C) * 0.72
		out.append(p)
	return out


## Paredes sólidas (fuera del borde) + pilares, para los StaticBody2D.
static func solids() -> Array[Rect2]:
	var t := 40.0
	var out: Array[Rect2] = [
		Rect2(R.position.x - t, R.position.y - t, R.size.x + t * 2, t),
		Rect2(R.position.x - t, R.end.y, R.size.x + t * 2, t),
		Rect2(R.position.x - t, R.position.y, t, R.size.y),
		Rect2(R.end.x, R.position.y, t, R.size.y),
	]
	for p in PILLARS:
		out.append(pillar_rect(p))
	return out
