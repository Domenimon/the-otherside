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
const PILLARS := [Vector2(150, 150), Vector2(370, 150), Vector2(150, 370), Vector2(370, 370)]
const RIM_Z := 16.0
const DAWN_START := Vector2(260, 430)

# paleta fría del Reino (placeholder)
const FLOOR_A := Color("#1c1a3c")
const FLOOR_B := Color("#221f48")
const THREAD := Color("#3fe0d8")      # hilo cian del tejido
const RIM_L := Color("#2a2656")
const RIM_R := Color("#211e47")
const RIM_TOP := Color("#3b357a")


static func pillar_rect(c: Vector2) -> Rect2:
	return Rect2(c - Vector2(PILLAR, PILLAR) * 0.5, Vector2(PILLAR, PILLAR))


## Puntos de aparición: anillo simétrico de 8 alrededor del centro, entre pilares.
static func spawn_points() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for k in 8:
		out.append(C + Vector2.from_angle(TAU * k / 8.0 + PI / 8.0) * 150.0)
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
