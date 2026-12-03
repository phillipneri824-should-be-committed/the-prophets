@tool
extends Node2D

## Paints the hub town's ground, path and palisade with the shared terrain TileSet (story 4.4).
## Runs in the editor too, so the town shows dressed when opened. The parent HubTown's `town_id`
## picks the look: Joppa is sandy with a paved street, Jerusalem is grassy with a dirt road.
##
## The layers are visual only (`collision_enabled = false`). The town's StaticBody2D walls, tents,
## campfire and crate keep their colliders, so the hub pattern (C4) is unchanged.

const TOWN := 0  # kenney_tiny_town
const PROPHETS := 3  # prophets_terrain (in-house)

## Town area in tiles: 50 x 31 (800 x 496 px). Row 0 / row 30 and column 0 / column 49 are palisade.
const COLS := 50
const ROWS := 31
## The main street runs east-west through these two rows (y 240..272).
const PATH_ROWS := [15, 16]

# Palisade (Tiny Town fence).
const FENCE_TL := Vector2i(8, 3)
const FENCE_H := Vector2i(9, 3)
const FENCE_TR := Vector2i(10, 3)
const FENCE_L := Vector2i(8, 4)
const FENCE_R := Vector2i(10, 4)

# Jerusalem: grass with flowers, dirt road 9-slice (top row / bottom row of the road).
const GRASS := Vector2i(0, 0)
const GRASS_VARIANTS := [Vector2i(1, 0), Vector2i(2, 0)]
const ROAD_TOP := [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]
const ROAD_BOTTOM := [Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3)]

# Joppa: in-house sand with tufts and an in-house cobbled street.
const SAND := Vector2i(2, 0)
const SAND_TUFTS := [Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3)]  # Tiny Town
const COBBLES := Vector2i(6, 1)  # prophets_terrain

@export var repaint_in_editor := false:
	set(value):
		repaint_in_editor = false
		if Engine.is_editor_hint() and is_inside_tree():
			paint()


func _ready() -> void:
	paint()


func town_id() -> String:
	var hub := get_parent()
	if hub == null:
		return ""
	var id = hub.get("town_id")
	return str(id) if id != null else ""


func paint() -> void:
	var ground := get_node_or_null("Ground") as TileMapLayer
	var fence := get_node_or_null("Palisade") as TileMapLayer
	if ground == null or fence == null:
		push_error("town_tiles: needs Ground and Palisade TileMapLayer children")
		return
	ground.clear()
	fence.clear()
	ground.collision_enabled = false
	fence.collision_enabled = false
	var coastal := town_id() == "joppa"
	for y in ROWS:
		for x in COLS:
			var c := Vector2i(x, y)
			if y in PATH_ROWS and x >= 1 and x <= COLS - 2:
				_paint_street(ground, c, coastal)
			elif coastal:
				var h := _hash(x, y) % 24
				if h < SAND_TUFTS.size():
					ground.set_cell(c, TOWN, SAND_TUFTS[h])
				else:
					ground.set_cell(c, PROPHETS, SAND)
			else:
				var h := _hash(x, y) % 16
				if h < GRASS_VARIANTS.size():
					ground.set_cell(c, TOWN, GRASS_VARIANTS[h])
				else:
					ground.set_cell(c, TOWN, GRASS)
	_paint_palisade(fence)


func _paint_street(ground: TileMapLayer, c: Vector2i, coastal: bool) -> void:
	if coastal:
		ground.set_cell(c, PROPHETS, COBBLES)
		return
	var row: Array = ROAD_TOP if c.y == PATH_ROWS[0] else ROAD_BOTTOM
	var i := 1
	if c.x == 1:
		i = 0
	elif c.x == COLS - 2:
		i = 2
	ground.set_cell(c, TOWN, row[i])


func _paint_palisade(fence: TileMapLayer) -> void:
	for x in COLS:
		var top := FENCE_H
		if x == 0:
			top = FENCE_TL
		elif x == COLS - 1:
			top = FENCE_TR
		fence.set_cell(Vector2i(x, 0), TOWN, top)
		if x > 0 and x < COLS - 1:
			fence.set_cell(Vector2i(x, ROWS - 1), TOWN, FENCE_H)
	for y in range(1, ROWS):
		fence.set_cell(Vector2i(0, y), TOWN, FENCE_L)
		fence.set_cell(Vector2i(COLS - 1, y), TOWN, FENCE_R)


## Well-mixed per-tile hash, so scattered detail doesn't line up in diagonals.
static func _hash(x: int, y: int) -> int:
	var h := (x * 374761393 + y * 668265263) & 0xffffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
	return (h ^ (h >> 16)) & 0x7fffffff
