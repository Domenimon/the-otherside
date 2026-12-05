class_name Weapon
extends RefCounted
## Un arma = tres ataques: "light" (click izq.), "heavy" (click der.) y "special" (Q).
## Cada ataque es un diccionario de datos; Dawn los ejecuta y el FX los dibuja.
## Cambiar de arma (o hacerle un rework) = cambiar estos datos, no el código de Dawn.
##
## Campos de un ataque:
##   shape     "arc" (golpe en abanico frente a Dawn) o "ring" (onda alrededor de Dawn)
##   windup    segundos de carga antes de golpear (se puede cancelar con el dash)
##   active    segundos en que el golpe puede conectar
##   cooldown  segundos desde que empieza hasta poder volver a usarlo
##   damage    daño base (se multiplica por los buffs de la run)
##   range     alcance en px de mundo (radio máximo para "ring")
##   arc       medio ángulo del abanico (radianes), solo "arc"
##   knock     empuje al enemigo
##   lunge     cuánto avanza Dawn al golpear (px)
##   move      multiplicador de velocidad de Dawn mientras carga / golpea
##   shake     sacudida de cámara al conectar
##   color     color del trazo

var id := ""
var name := ""
var attacks := {}


func attack(kind: String) -> Dictionary:
	return attacks.get(kind, {})


## El osito: la primera arma (biblia §7). Valores de tuning, no canon.
## [CONFIRMAR] qué hace el special del teddy cuando se haga la sesión de armas;
## por ahora es una onda en anillo genérica.
static func teddy() -> Weapon:
	var w := Weapon.new()
	w.id = "teddy"
	w.name = "TEDDY"
	w.attacks = {
		"light": {
			"shape": "arc", "windup": 0.0, "active": 0.15, "cooldown": 0.35,
			"damage": 10.0, "range": 30.0, "arc": PI / 3.0 + 0.35, "knock": 240.0,
			"lunge": 8.0, "move": 1.0, "shake": 3.0, "color": Pal.CYAN,
		},
		"heavy": {
			"shape": "arc", "windup": 0.32, "active": 0.18, "cooldown": 0.95,
			"damage": 25.0, "range": 40.0, "arc": 1.75, "knock": 430.0,
			"lunge": 18.0, "move": 0.35, "shake": 7.0, "color": Pal.MAGENTA,
		},
		"special": {
			"shape": "ring", "windup": 0.12, "active": 0.28, "cooldown": 6.0,
			"damage": 20.0, "range": 72.0, "knock": 380.0,
			"lunge": 0.0, "move": 0.2, "shake": 8.0, "color": Pal.GOLD,
		},
	}
	return w
