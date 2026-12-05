# THE OTHERSIDE — hub del Acto 1 (Godot 4.7)

Port 1:1 del prototipo JS v2.0 (`JoaoBrain/01-Proyectos/The-Otherside/prototipo/`).
Dawn en la casa con Echo y Rose: vista isométrica 2:1, cámara que sigue a Dawn, paleta dorada del Acto 1. Todo el arte es placeholder dibujado por código y el audio es sintetizado (ya no hace falta WebAudio).

**Primera run (placeholder jugable).** Tocar el espejo cruza a un cuarto de The Otherside: una arena simétrica con 3 olas de enemigos. Dawn tiene 3 corazones. Si limpia la última ola aparece el espejo de regreso y vuelve a la casa frente al espejo. Si cae, despierta junto a su cama (dormir = reinicio).

Docs de diseño (biblia, guía visual, spec, sheets): `JoaoBrain/01-Proyectos/The-Otherside/docs/`.

## Correr

- Abrir la carpeta en Godot 4.7 y darle Play (F5). La escena principal es `scenes/main.tscn`.
- Recorrido automático (sirve para revisar sin jugar):
  `Godot --path . -- --autotest --shots=/ruta/capturas`
  Recorre la casa, cruza el espejo, un bot pelea las 3 olas y vuelve por el portal, después hace una segunda run dejándose caer y verifica que Dawn despierte en su cama. Termina con `RESULT PASS/FAIL`. Con `--headless --fast` corre sin ventana y al doble de velocidad (sin capturas).

## Controles

| Input | Acción |
|---|---|
| WASD / flechas | Movimiento en 8 direcciones con aceleración y fricción |
| Click izquierdo | Swing del teddy hacia el cursor (arco cian de 120°, lunge de 8 px, cooldown de 350 ms) |
| Shift | Dash de 140 px con trail cian (cooldown de 600 ms, no atraviesa paredes). En la run atraviesa enemigos y es invulnerable |

## La run

| Pieza | Comportamiento |
|---|---|
| Dawn | 3 corazones, 1 s de invulnerabilidad tras un golpe (parpadea), knockback |
| Teddy | 1 de daño por swing; cada enemigo recibe un solo golpe por swing; empuja al enemigo |
| Espiral (`chaser`) | 3 de vida, lento (48 px/s), te persigue sin parar |
| Rombo (`charger`) | 2 de vida. Se acerca, avisa en naranja con una línea en el piso (0.65 s), embiste a 340 px/s. Si choca queda aturdido. Pegarle mientras avisa lo interrumpe |
| Olas | 1: 3 espirales · 2: 2 rombos + 2 espirales · 3: 3 rombos + 3 espirales |

Los enemigos son formas abstractas a propósito: su diseño real está **[CONFIRMAR]** (la biblia todavía no los define). El cuarto es un bioma placeholder hasta que exista el mapa emocional de biomas. Echo se queda en la casa.

## Estructura

```
scenes/main.tscn        la casa. Árbol: Sky · World(Floor, DashTrail, YSort, FX, Lighting) · Camera · Overlay · Sfx
scenes/run.tscn         la run (mismo árbol + World/Physics con los cuerpos físicos)
scripts/main.gd         arma la casa desde los datos, cámara, espejo (cruce a la run) y spawn al volver
scripts/core/
  iso.gd                proyección iso 2:1 (proj/unproj) y utilidades
  house_data.gd         layout en coordenadas de mundo: cuartos, paredes, puertas, muebles, juguetes y colisión AABB
  pal.gd                paleta del Acto 1
  game.gd               estado compartido entre escenas, transiciones con fundido, input
  iso_node.gd           base de dibujo: P(), iso_box(), elipses...
scripts/world/          piso, paredes, postes, arte de pared, muebles, espejo
scripts/actors/         dawn.gd (vida, daño, dash invulnerable) · echo.gd · rose.gd
scripts/run/            run.gd (olas, muerte, portal) · arena.gd (layout) · enemy.gd · portal.gd · piso, pilares y luz del Reino
scripts/fx/             trail, partículas + arco de ataque, luz, cielo, viñeta, audio sintetizado
scripts/debug/          autotest.gd
```

**Cómo funciona.** La lógica vive en coordenadas de mundo top-down (igual que en el prototipo JS). Cada cosa que tiene altura es un nodo dentro de `World/YSort`, colocado en la proyección de su esquina frontal, y Godot lo ordena por profundidad. Ese y-sort reemplaza el `list.sort` del JS.

En la run la colisión es física de Godot: cada actor tiene un `CharacterBody2D` invisible dentro de `World/Physics`, posicionado en coordenadas de mundo, y el nodo visible lo sigue en la proyección. Capas: 1 paredes, 2 Dawn (solo choca con paredes), 3 enemigos (chocan con paredes y entre sí). La casa sigue con el AABB del prototipo.

## Pendiente / próximos pasos

- Cambiar el arte procedural por sprites reales (los `_draw()` de `actors/` son el punto de reemplazo).
- Diseño real de los enemigos y del bioma (depende del mapa emocional de biomas).
- Balance: el bot del autotest limpia la run sin recibir daño. Falta probarla con manos humanas.
- La casa sigue con colisión AABB; pasarla a física cuando haga falta.
- Al cerrar aparece un warning por un `AudioStreamGeneratorPlayback`. No afecta el juego.

*«Ella entiende todo»*
