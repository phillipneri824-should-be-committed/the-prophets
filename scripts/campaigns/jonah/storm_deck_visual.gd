extends Node2D

## Procedural pixel-art ship deck for `ship_deck.tscn` (UX §5.2, §5.3 D6).
## Main deck fill uses `#E0C4A2` (Demon contrast 3.18:1) with `#C77857` timber accents,
## `#83553E` plank seams, and `#3F2631` INK outlines.

const DECK_WIDTH := 864.0
const DECK_FLOOR_Y := 288.0
const DECK_BOTTOM_Y := 360.0
const RAIL_TOP_Y := 268.0
const MAST_X := 424.0
const MAST_W := 16.0

const INK := Color("#3F2631")
const DECK_MAIN := Color("#E0C4A2")
const DECK_TIMBER := Color("#C77857")
const DECK_SEAM := Color("#83553E")
const RAIL_WOOD := Color("#9A744F")
const MAST_WOOD := Color("#644634")
const MAST_HIGHLIGHT := Color("#83553E")
const SAIL_CLOTH := Color("#D8C7B2")
const SAIL_SHADOW := Color("#A89682")
const ROPE_COLOR := Color("#B8986E")


func _draw() -> void:
	_draw_rigging_and_mast()
	_draw_ratlines()
	_draw_crows_nest()
	_draw_quarterdeck()
	_draw_forecastle()
	_draw_deck_rail()
	_draw_deck_props()
	_draw_deck_boards()


## Ratlines up the mast. These match the MastLadder zone (x 420..444, y 70..288) in ship_deck.tscn.
func _draw_ratlines() -> void:
	var left := 420.0
	var right := 444.0
	draw_line(Vector2(left, 70.0), Vector2(left, DECK_FLOOR_Y), ROPE_COLOR, 1.0)
	draw_line(Vector2(right, 70.0), Vector2(right, DECK_FLOOR_Y), ROPE_COLOR, 1.0)
	var y := 82.0
	while y < DECK_FLOOR_Y - 4.0:
		draw_line(Vector2(left, y), Vector2(right, y), INK, 1.0)
		y += 12.0


## Crow's nest on the mast top. Matches the CrowsNest platform (x 408..456, top y 70).
func _draw_crows_nest() -> void:
	draw_line(Vector2(410.0, 70.0), Vector2(410.0, 56.0), INK, 1.0)
	draw_line(Vector2(454.0, 70.0), Vector2(454.0, 56.0), INK, 1.0)
	draw_rect(Rect2(408.0, 55.0, 48.0, 2.0), INK)
	draw_rect(Rect2(407.0, 69.0, 50.0, 8.0), INK)
	draw_rect(Rect2(408.0, 70.0, 48.0, 6.0), RAIL_WOOD)
	draw_rect(Rect2(408.0, 70.0, 48.0, 2.0), DECK_TIMBER)


## Raised stern on the left. Matches the Quarterdeck platform (x 16..64, top y 252).
func _draw_quarterdeck() -> void:
	_draw_raised_platform(16.0, 48.0, 252.0)


## Raised bow on the right. Matches the Forecastle platform (x 800..848, top y 252).
func _draw_forecastle() -> void:
	_draw_raised_platform(800.0, 48.0, 252.0)


func _draw_raised_platform(x: float, w: float, top: float) -> void:
	for post_x in [x + 4.0, x + w - 8.0]:
		draw_rect(Rect2(post_x - 1.0, top + 12.0, 6.0, DECK_FLOOR_Y - top - 12.0), INK)
		draw_rect(Rect2(post_x, top + 12.0, 4.0, DECK_FLOOR_Y - top - 12.0), RAIL_WOOD)
	draw_rect(Rect2(x - 1.0, top - 1.0, w + 2.0, 14.0), INK)
	draw_rect(Rect2(x, top, w, 12.0), DECK_TIMBER)
	draw_rect(Rect2(x, top, w, 2.0), DECK_MAIN)
	draw_rect(Rect2(x, top + 6.0, w, 1.0), DECK_SEAM)


func _draw_rigging_and_mast() -> void:
	# Diagonal shroud/rigging lines from upper mast down to the deck rail.
	var mast_center_x := MAST_X + MAST_W * 0.5
	for offset in [-160.0, -96.0, 96.0, 160.0]:
		draw_line(
			Vector2(mast_center_x, 128.0),
			Vector2(mast_center_x + offset, RAIL_TOP_Y + 4.0),
			INK,
			1.0,
		)

	# Main mast shaft with INK outline and wood highlight.
	draw_rect(Rect2(MAST_X - 1.0, 36.0, MAST_W + 2.0, DECK_FLOOR_Y - 36.0), INK)
	draw_rect(Rect2(MAST_X, 36.0, MAST_W, DECK_FLOOR_Y - 36.0), MAST_WOOD)
	draw_rect(Rect2(MAST_X + 2.0, 36.0, 4.0, DECK_FLOOR_Y - 36.0), MAST_HIGHLIGHT)

	# Rope lashings around the mast.
	for band_y in [168.0, 174.0, 224.0, 260.0]:
		draw_rect(Rect2(MAST_X - 1.0, band_y, MAST_W + 2.0, 3.0), ROPE_COLOR)
		draw_rect(Rect2(MAST_X - 1.0, band_y + 3.0, MAST_W + 2.0, 1.0), INK)

	# Yardarm & furled storm sail (visible in the 1.5x camera view around y = 156..170).
	var yard_x := MAST_X - 92.0
	var yard_w := 200.0
	var yard_y := 158.0
	draw_rect(Rect2(yard_x - 1.0, yard_y - 1.0, yard_w + 2.0, 7.0), INK)
	draw_rect(Rect2(yard_x, yard_y, yard_w, 5.0), MAST_WOOD)
	draw_rect(Rect2(yard_x + 10.0, yard_y + 4.0, yard_w - 20.0, 8.0), INK)
	draw_rect(Rect2(yard_x + 11.0, yard_y + 4.0, yard_w - 22.0, 6.0), SAIL_CLOTH)
	draw_rect(Rect2(yard_x + 11.0, yard_y + 8.0, yard_w - 22.0, 2.0), SAIL_SHADOW)
	# Reefing ties along the furled sail.
	var tie_x := yard_x + 28.0
	while tie_x < yard_x + yard_w - 20.0:
		draw_rect(Rect2(tie_x, yard_y + 3.0, 2.0, 8.0), ROPE_COLOR)
		tie_x += 32.0


func _draw_deck_rail() -> void:
	# Background rail opening shadow band.
	draw_rect(Rect2(0.0, RAIL_TOP_Y + 5.0, DECK_WIDTH, DECK_FLOOR_Y - RAIL_TOP_Y - 5.0), Color(0.114, 0.231, 0.325, 0.35))

	# Spaced vertical balusters every 32 px.
	var post_x := 16.0
	while post_x < DECK_WIDTH:
		draw_rect(Rect2(post_x - 1.0, RAIL_TOP_Y + 4.0, 6.0, DECK_FLOOR_Y - RAIL_TOP_Y - 4.0), INK)
		draw_rect(Rect2(post_x, RAIL_TOP_Y + 4.0, 4.0, DECK_FLOOR_Y - RAIL_TOP_Y - 4.0), RAIL_WOOD)
		draw_rect(Rect2(post_x, RAIL_TOP_Y + 4.0, 1.0, DECK_FLOOR_Y - RAIL_TOP_Y - 4.0), DECK_TIMBER)
		post_x += 32.0

	# Top handrail beam with INK outline and warm timber highlight.
	draw_rect(Rect2(0.0, RAIL_TOP_Y - 1.0, DECK_WIDTH, 7.0), INK)
	draw_rect(Rect2(0.0, RAIL_TOP_Y, DECK_WIDTH, 5.0), RAIL_WOOD)
	draw_rect(Rect2(0.0, RAIL_TOP_Y, DECK_WIDTH, 2.0), DECK_TIMBER)

	# Lower kick-board right above the deck floor.
	draw_rect(Rect2(0.0, DECK_FLOOR_Y - 4.0, DECK_WIDTH, 4.0), DECK_SEAM)
	draw_rect(Rect2(0.0, DECK_FLOOR_Y - 5.0, DECK_WIDTH, 1.0), INK)


func _draw_deck_props() -> void:
	# Stern cargo crate & barrel (far left, behind Captain).
	_draw_crate(20.0, DECK_FLOOR_Y - 16.0, 16.0, 16.0)
	_draw_barrel(38.0, DECK_FLOOR_Y - 14.0, 12.0, 14.0)

	# Coiled rope near the mast base.
	_draw_rope_coil(406.0, DECK_FLOOR_Y - 6.0)

	# Bow cargo crate & barrel (far right, near the sea rail).
	_draw_barrel(810.0, DECK_FLOOR_Y - 14.0, 12.0, 14.0)
	_draw_crate(824.0, DECK_FLOOR_Y - 16.0, 16.0, 16.0)


func _draw_crate(x: float, y: float, w: float, h: float) -> void:
	draw_rect(Rect2(x - 1.0, y - 1.0, w + 2.0, h + 2.0), INK)
	draw_rect(Rect2(x, y, w, h), RAIL_WOOD)
	draw_rect(Rect2(x + 2.0, y + 2.0, w - 4.0, h - 4.0), DECK_TIMBER)
	draw_rect(Rect2(x, y + h * 0.5 - 1.0, w, 2.0), DECK_SEAM)


func _draw_barrel(x: float, y: float, w: float, h: float) -> void:
	draw_rect(Rect2(x - 1.0, y - 1.0, w + 2.0, h + 2.0), INK)
	draw_rect(Rect2(x, y, w, h), DECK_SEAM)
	draw_rect(Rect2(x + 2.0, y + 1.0, w - 4.0, h - 2.0), RAIL_WOOD)
	draw_rect(Rect2(x, y + 3.0, w, 2.0), INK)
	draw_rect(Rect2(x, y + h - 5.0, w, 2.0), INK)


func _draw_rope_coil(x: float, y: float) -> void:
	draw_rect(Rect2(x - 1.0, y - 1.0, 14.0, 7.0), INK)
	draw_rect(Rect2(x, y, 12.0, 5.0), ROPE_COLOR)
	draw_rect(Rect2(x + 2.0, y + 2.0, 8.0, 1.0), DECK_SEAM)


func _draw_deck_boards() -> void:
	# Main deck floor in `#E0C4A2` (D6: preserves 3.18:1 Demon contrast).
	draw_rect(Rect2(0.0, DECK_FLOOR_Y, DECK_WIDTH, DECK_BOTTOM_Y - DECK_FLOOR_Y), DECK_MAIN)

	# Top edge shadow line where feet meet the deck.
	draw_rect(Rect2(0.0, DECK_FLOOR_Y, DECK_WIDTH, 2.0), DECK_TIMBER)

	# Horizontal plank seams every 12 px down to the hull trim.
	var row := 0
	var y := DECK_FLOOR_Y + 12.0
	while y < 336.0:
		draw_rect(Rect2(0.0, y, DECK_WIDTH, 1.0), DECK_SEAM)
		# Staggered vertical plank joints + peg dots.
		var offset := 0.0 if (row % 2) == 0 else 28.0
		var x := offset
		while x < DECK_WIDTH:
			draw_rect(Rect2(x, y - 11.0, 1.0, 11.0), DECK_SEAM)
			draw_rect(Rect2(x + 3.0, y - 6.0, 1.0, 1.0), DECK_SEAM)
			x += 56.0
		row += 1
		y += 12.0

	# Lower hull trim band along the bottom of the frame (y = 336..360).
	draw_rect(Rect2(0.0, 336.0, DECK_WIDTH, 2.0), INK)
	draw_rect(Rect2(0.0, 338.0, DECK_WIDTH, 22.0), DECK_TIMBER)
	draw_rect(Rect2(0.0, 348.0, DECK_WIDTH, 12.0), DECK_SEAM)
