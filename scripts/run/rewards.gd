class_name Rewards
## Recompensas entre cuartos. Al limpiar un cuarto aparecen dos puertas, cada una
## con una recompensa de un TIPO distinto, elegida al azar con peso.
##
## Agregar un tipo nuevo = una entrada en TYPES + una rama en _make() y apply().
## Los contenidos concretos (qué buffs, qué reworks) son PLACEHOLDER de prueba:
## [CONFIRMAR] con Joao en la sesión de armas / progresión.

const TYPES := {
	"currency": {"label": "MONEDA", "color": Color("#ffce7a"), "weight": 3.0},
	"buff": {"label": "BUFF", "color": Color("#ff4f9a"), "weight": 3.0},
	"weapon": {"label": "ARMA", "color": Color("#3fe0d8"), "weight": 2.0},
	"meta": {"label": "META", "color": Color("#b89cff"), "weight": 1.5},
}

## Buffs de prueba: modifican Game.run_mods.
const BUFFS := [
	{"id": "dmg", "text": "+15% DAÑO", "mod": "damage", "mult": 1.15},
	{"id": "spd", "text": "+10% VELOCIDAD", "mod": "speed", "mult": 1.10},
	{"id": "hp", "text": "+15 VIDA MÁX", "max_hp": 15},
]
## Reworks de arma de prueba: modifican un ataque concreto del arma equipada.
const REWORKS := [
	{"id": "heavy_pow", "text": "HEAVY +40% DAÑO", "attack": "heavy", "field": "damage", "mult": 1.4},
	{"id": "special_cd", "text": "SPECIAL RECARGA -30%", "attack": "special", "field": "cooldown", "mult": 0.7},
	{"id": "light_reach", "text": "LIGERO +25% ALCANCE", "attack": "light", "field": "range", "mult": 1.25},
]


## n recompensas de tipos distintos.
static func roll(n := 2) -> Array:
	var pool := TYPES.keys()
	var out := []
	for i in n:
		if pool.is_empty():
			break
		var total := 0.0
		for t in pool:
			total += TYPES[t].weight
		var r := randf() * total
		var pick: String = pool[0]
		for t in pool:
			r -= TYPES[t].weight
			if r <= 0.0:
				pick = t
				break
		pool.erase(pick)
		out.append(_make(pick))
	return out


static func _make(type: String) -> Dictionary:
	var r := {"type": type, "label": TYPES[type].label, "color": TYPES[type].color}
	match type:
		"currency":
			r.amount = 20 + randi() % 21
			r.text = "+%d MONEDA" % r.amount
		"meta":
			r.amount = 3 + randi() % 3
			r.text = "+%d META" % r.amount
		"buff":
			var b: Dictionary = BUFFS[randi() % BUFFS.size()]
			r.data = b
			r.text = b.text
		"weapon":
			var w: Dictionary = REWORKS[randi() % REWORKS.size()]
			r.data = w
			r.text = w.text
	return r


static func apply(r: Dictionary) -> void:
	match r.type:
		"currency":
			Game.run_currency += r.amount
		"meta":
			Game.meta_currency += r.amount
		"buff":
			var b: Dictionary = r.data
			if b.has("mod"):
				Game.run_mods[b.mod] = Game.run_mods.get(b.mod, 1.0) * b.mult
			if b.has("max_hp"):
				Game.run_max_hp += b.max_hp
				Game.run_hp += b.max_hp
		"weapon":
			var w: Dictionary = r.data
			var atk: Dictionary = Game.weapon.attacks[w.attack]
			atk[w.field] = atk[w.field] * w.mult
	Game.run_rewards.append(r.text)
