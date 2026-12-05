# THE OTHERSIDE — hub del Acto 1 (Godot 4.7)

Port 1:1 del prototipo JS v2.0 (`JoaoBrain/01-Proyectos/The-Otherside/prototipo/`).
Dawn en la casa con Echo y Rose: vista isométrica 2:1, cámara que sigue a Dawn, paleta dorada del Acto 1. Todo el arte es placeholder dibujado por código y el audio es sintetizado (ya no hace falta WebAudio).

Docs de diseño (biblia, guía visual, spec, sheets): `JoaoBrain/01-Proyectos/The-Otherside/docs/`.

## Correr

- Abrir la carpeta en Godot 4.7 y darle Play (F5). La escena principal es `scenes/main.tscn`.
- Recorrido automático con capturas (sirve para revisar sin jugar):
  `Godot --path . -- --autotest --shots=/ruta/capturas`

## Controles

| Input | Acción |
|---|---|
| WASD / flechas | Movimiento en 8 direcciones con aceleración y fricción |
| Click izquierdo | Swing del teddy hacia el cursor (arco cian de 120°, lunge de 8 px, cooldown de 350 ms) |
| Shift | Dash de 140 px con trail cian (cooldown de 600 ms, no atraviesa paredes) |

## Estructura

```
scenes/main.tscn        árbol: Sky · World(Floor, DashTrail, YSort, FX, Lighting) · Camera · Overlay · Sfx
scripts/main.gd         arma la casa desde los datos, cámara, espejo y mezcla del audio
scripts/core/
  iso.gd                proyección iso 2:1 (proj/unproj) y utilidades
  house_data.gd         layout en coordenadas de mundo: cuartos, paredes, puertas, muebles, juguetes y colisión AABB
  pal.gd                paleta del Acto 1
  game.gd               estado compartido + registro de acciones de input
  iso_node.gd           base de dibujo: P(), iso_box(), elipses...
scripts/world/          piso, paredes, postes, arte de pared, muebles, espejo
scripts/actors/         dawn.gd · echo.gd · rose.gd
scripts/fx/             trail, partículas + arco de ataque, luz, cielo, viñeta, audio sintetizado
scripts/debug/          autotest.gd
```

**Cómo funciona.** La lógica vive en coordenadas de mundo top-down (igual que en el prototipo JS). Cada cosa que tiene altura es un nodo dentro de `World/YSort`, colocado en la proyección de su esquina frontal, y Godot lo ordena por profundidad. Ese y-sort reemplaza el `list.sort` del JS.

## Pendiente / próximos pasos

- Cambiar el arte procedural por sprites reales (los `_draw()` de `actors/` son el punto de reemplazo).
- La colisión sigue siendo el AABB del prototipo. Cuando entren enemigos conviene pasarla a física de Godot (CharacterBody2D + TileMap).
- Al cerrar aparece un warning por un `AudioStreamGeneratorPlayback`. No afecta el juego.

*«Ella entiende todo»*
