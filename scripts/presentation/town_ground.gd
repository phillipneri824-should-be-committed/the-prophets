extends TileMapLayer

## Paints a 16 px town ground from the shared terrain TileSet (step 3 of the 16 px baseline; ported
## from the prototype's town_tiles.gd). Two looks: grassy with a dirt street (Gath-hepher, the
## prototype's Jerusalem), and coastal with sand tufts and a cobbled street (Joppa, the prototype's
## harbor town). The layer is visual only: collision is off, so the town's own StaticBody2D walls and
## buildings keep the colliders.

const TOWN := 0  # kenney_tiny_town source in terrain.tres (sources/0)
const PROPHETS := 3  # prophets_terrain source in terrain.tres (sources/3)
const GRASS := Vector2i(0, 0)
const GRASS_VARIANTS := [Vector2i(1, 0), Vector2i(2, 0)]
const ROAD_TOP := [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]
const ROAD_BOTTOM := [Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3)]
const DIRT_CENTER := Vector2i(1, 2)  # kenney_tiny_town solid dirt fill for side paths/squares
const SAND := Vector2i(2, 0)  # prophets_terrain
const SAND_TUFTS := [Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3)]  # kenney_tiny_town
const COBBLES := Vector2i(6, 1)  # prophets_terrain

## Town area in 16 px cells. The defaults, 40 x 23, cover the 640 x 360 viewport (the last row runs
## under the south border). Larger towns override them in their scene (Gath-hepher: 60 x 34).
@export var columns := 40
@export var rows := 23
## The street: two cell rows (y 240..272) from x 48 to road_last_column, as the prototype's hub street.
const ROAD_ROWS := [15, 16]
const ROAD_FIRST_COLUMN := 3
@export var road_last_column := 36

## Coastal look (Joppa): sand with tufts and a cobbled street instead of grass and dirt.
@export var coastal := false
## Whether the town gets its two-row street. Plain open ground (the blank site) turns it off.
@export var street := true
## Optional dirt side-paths and village squares (in 16 px cell coordinates). Empty by default.
@export var side_paths: Array[Rect2i] = []


func _ready() -> void:
	collision_enabled = false
	paint()


func paint() -> void:
	clear()
	for y in rows:
		for x in columns:
			var cell := Vector2i(x, y)
			if street and y in ROAD_ROWS and x >= ROAD_FIRST_COLUMN and x <= road_last_column:
				_paint_street(cell)
			elif _in_side_path(cell):
				set_cell(cell, TOWN, DIRT_CENTER)
			elif coastal:
				var h := _hash(x, y) % 24
				if h < SAND_TUFTS.size():
					set_cell(cell, TOWN, SAND_TUFTS[h])
				else:
					set_cell(cell, PROPHETS, SAND)
			else:
				var h := _hash(x, y) % 16
				var atlas: Vector2i = GRASS_VARIANTS[h] if h < GRASS_VARIANTS.size() else GRASS
				set_cell(cell, TOWN, atlas)


func _paint_street(cell: Vector2i) -> void:
	if coastal:
		set_cell(cell, PROPHETS, COBBLES)
		return
	var row: Array = ROAD_TOP if cell.y == ROAD_ROWS[0] else ROAD_BOTTOM
	var index := 1
	if cell.x == ROAD_FIRST_COLUMN:
		index = 0
	elif cell.x == road_last_column:
		index = 2
	set_cell(cell, TOWN, row[index])


func _in_side_path(cell: Vector2i) -> bool:
	for rect in side_paths:
		if rect.has_point(cell):
			return true
	return false


## True for cells a villager may walk: the street rows and the side-paths. The single walkable
## source for village routing (spec-village-npc-routines).
func is_path_cell(cell: Vector2i) -> bool:
	if street and cell.y in ROAD_ROWS and cell.x >= ROAD_FIRST_COLUMN and cell.x <= road_last_column:
		return true
	return _in_side_path(cell)


## Well-mixed per-cell hash, so scattered detail doesn't line up in diagonals.
static func _hash(x: int, y: int) -> int:
	var h := (x * 374761393 + y * 668265263) & 0xffffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
	return (h ^ (h >> 16)) & 0x7fffffff
