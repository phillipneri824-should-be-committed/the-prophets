extends Node2D

## A small thorny bramble patch drawn in the 16 px palette (used around the stuck sheep in
## Gath-hepher so the "stuck in the brambles" beat reads visually).

const DARK_BUSH := Color("#2B4A2F")
const MID_BUSH := Color("#3E6940")
const THORN := Color("#3F2631")
const TWIG := Color("#6B4423")


func _draw() -> void:
	# Soft ground shadow
	draw_rect(Rect2(-13, -3, 26, 5), Color(0.12, 0.16, 0.12, 0.35))
	# Back leafy clumps
	draw_rect(Rect2(-12, -11, 10, 9), DARK_BUSH)
	draw_rect(Rect2(2, -10, 10, 8), DARK_BUSH)
	draw_rect(Rect2(-8, -14, 16, 10), DARK_BUSH)
	draw_rect(Rect2(-10, -10, 8, 6), MID_BUSH)
	draw_rect(Rect2(3, -9, 7, 5), MID_BUSH)
	draw_rect(Rect2(-5, -13, 10, 6), MID_BUSH)
	# Tangled thorny twigs
	draw_line(Vector2(-12, -6), Vector2(-3, -12), TWIG, 1.0)
	draw_line(Vector2(12, -5), Vector2(3, -11), TWIG, 1.0)
	draw_line(Vector2(-9, -2), Vector2(8, -8), TWIG, 1.0)
	for pos in [
		Vector2(-11, -9),
		Vector2(-7, -13),
		Vector2(0, -14),
		Vector2(7, -11),
		Vector2(11, -7),
		Vector2(-9, -4),
		Vector2(9, -3),
	]:
		draw_rect(Rect2(pos, Vector2(2, 2)), THORN)
