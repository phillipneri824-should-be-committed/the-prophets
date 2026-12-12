extends Node2D

## End-on / tipped barrel face (Donkey Kong roll). Drawn looking at the lid so the
## spinning X reads as the barrel tumbling sideways across the deck.

const INK := Color("#3F2631")
const WOOD := Color("#9A744F")
const WOOD_DARK := Color("#83553E")
const WOOD_LIGHT := Color("#C77857")
const RADIUS := 7.0


func _draw() -> void:
	# Ink rim, wood lid, inner ring, classic X staves.
	draw_circle(Vector2.ZERO, RADIUS + 1.0, INK)
	draw_circle(Vector2.ZERO, RADIUS, WOOD)
	draw_arc(Vector2.ZERO, RADIUS - 2.0, 0.0, TAU, 24, WOOD_DARK, 1.5, true)
	draw_circle(Vector2.ZERO, 1.5, WOOD_LIGHT)
	var arm := RADIUS - 1.5
	draw_line(Vector2(-arm, -arm), Vector2(arm, arm), INK, 1.5)
	draw_line(Vector2(-arm, arm), Vector2(arm, -arm), INK, 1.5)
	# Tiny highlight so the face doesn't read as a flat coin.
	draw_circle(Vector2(-2.5, -2.5), 1.0, Color(WOOD_LIGHT, 0.55))
