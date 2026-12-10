extends TileMapLayer

## Paints a 16 px town ground from the shared terrain TileSet (step 3 of the 16 px baseline; ported
## from the prototype's town_tiles.gd). Gath-hepher is grassy with a dirt street, like the prototype's
## Jerusalem. The layer is visual only: collision is off, so the town's own StaticBody2D walls and
## buildings keep the colliders.

const TOWN := 0  # kenney_tiny_town source in terrain.tres (sources/0)
const GRASS := Vector2i(0, 0)
const GRASS_VARIANTS := [Vector2i(1, 0), Vector2i(2, 0)]
const ROAD_TOP := [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]
const ROAD_BOTTOM := [Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3)]

## Town area in 16 px cells: 40 x 23 covers the 640 x 360 viewport (the last row runs under the
## south border).
const COLUMNS := 40
const ROWS := 23
## The dirt street: two cell rows (y 240..272) from x 48 to x 592, as the prototype's hub street.
const ROAD_ROWS := [15, 16]
const ROAD_FIRST_COLUMN := 3
const ROAD_LAST_COLUMN := 36


func _ready() -> void:
	collision_enabled = false
	paint()


func paint() -> void:
	clear()
	for y in ROWS:
		for x in COLUMNS:
			var cell := Vector2i(x, y)
			if y in ROAD_ROWS and x >= ROAD_FIRST_COLUMN and x <= ROAD_LAST_COLUMN:
				set_cell(cell, TOWN, _road_tile(x, y))
			else:
				var h := _hash(x, y) % 16
				var atlas: Vector2i = GRASS_VARIANTS[h] if h < GRASS_VARIANTS.size() else GRASS
				set_cell(cell, TOWN, atlas)


func _road_tile(x: int, y: int) -> Vector2i:
	var row: Array = ROAD_TOP if y == ROAD_ROWS[0] else ROAD_BOTTOM
	var index := 1
	if x == ROAD_FIRST_COLUMN:
		index = 0
	elif x == ROAD_LAST_COLUMN:
		index = 2
	return row[index]


## Well-mixed per-cell hash, so scattered grass variants don't line up in diagonals.
static func _hash(x: int, y: int) -> int:
	var h := (x * 374761393 + y * 668265263) & 0xffffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
	return (h ^ (h >> 16)) & 0x7fffffff
