extends IsoNode
## Ghosting cian del dash (debajo de todo lo que tiene altura).


func _process(_dt: float) -> void:
	queue_redraw()


func _draw() -> void:
	var d := Game.dawn
	if d == null:
		return
	for t in d.trail:
		var a: float = (1.0 - t.age / 0.3) * 0.45
		var p := P(t.p.x, t.p.y)
		quad(p + Vector2(-10, -2), p + Vector2(10, -2), p + Vector2(5, -20), p + Vector2(-5, -20),
			Iso.alpha(Pal.CYAN, a))
