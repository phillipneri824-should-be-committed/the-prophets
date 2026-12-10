extends Node2D

## Paints a graybox test layout (the top-down test town or the side-scroll arena floor) with the 16 px
## terrain TileSet (step 3 of the 16 px baseline). The layouts keep the 32 px cell grid they were drawn
## on (20 x 12 cells, 640 x 384 px); each cell paints as a 2 x 2 block of 16 px tiles from terrain.tres.
## Visual only: the layer has collision off, so the scenes' own StaticBody2D colliders stay the contact.
##
## Cell codes: g grass, s sand, n dirt edge (top of the road or floor), d dirt edge (bottom),
## f dirt fill, . empty (the arena's pit).

@export_enum("town", "arena") var layout_name := "town"

const TERRAIN := preload("res://art/tiles/terrain/terrain.tres")
const TOWN := 0  # kenney_tiny_town (terrain.tres sources/0)
const PROPHETS := 3  # prophets_terrain (sources/3)
const GRASS := Vector2i(0, 0)
const GRASS_VARIANTS := [Vector2i(1, 0), Vector2i(2, 0)]
const SAND := Vector2i(2, 0)
const ROAD_TOP := Vector2i(1, 1)
const ROAD_BOTTOM := Vector2i(1, 3)
const DIRT_FILL := Vector2i(1, 2)

const CELL_COLUMNS := 20
const CELL_ROWS := 12

const LAYOUTS := {
	"town": [
		"gggggggggggggggggggg",
		"gggggggggggggggggggg",
		"ggggssssgggggggggggg",
		"ggggssssgggggggggggg",
		"ggggssssgggggggggggg",
		"gggggggggggggggggggg",
		"gggggggggggggggggggg",
		"nnnnnnnnnnnnnnnnnnnn",
		"dddddddddddddddddddd",
		"gggggggggggggggggggg",
		"gggggggggggggggggggg",
		"gggggggggggggggggggg",
	],
	"arena": [
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"....................",
		"nnnnnnnnnnnnnnn..nnn",
		"fffffffffffffff..fff",
		"fffffffffffffff..fff",
	],
}

var _layer: TileMapLayer
var _load_error := ""
var _unresolved_cells := 0
var _painted_cells := 0


func _ready() -> void:
	_layer = TileMapLayer.new()
	_layer.name = "Tiles"
	_layer.tile_set = TERRAIN
	_layer.collision_enabled = false
	add_child(_layer)
	_paint()


func _paint() -> void:
	_layer.clear()
	_painted_cells = 0
	_unresolved_cells = 0
	_load_error = ""
	if not LAYOUTS.has(layout_name):
		_load_error = "terrain layout '%s' does not exist" % layout_name
		return
	var rows: Array = LAYOUTS[layout_name]
	if rows.size() != CELL_ROWS:
		_load_error = "terrain layout '%s' has %d rows, expected %d" % [layout_name, rows.size(), CELL_ROWS]
		return
	for cell_y in CELL_ROWS:
		var row := str(rows[cell_y])
		if row.length() != CELL_COLUMNS:
			_load_error = "terrain layout '%s' row %d has %d cells" % [layout_name, cell_y, row.length()]
			return
		for cell_x in CELL_COLUMNS:
			var code := row[cell_x]
			for dy in 2:
				for dx in 2:
					_paint_tile(code, Vector2i(cell_x * 2 + dx, cell_y * 2 + dy))


func _paint_tile(code: String, cell: Vector2i) -> void:
	match code:
		".":
			return
		"g":
			var h := _hash(cell.x, cell.y) % 16
			var atlas: Vector2i = GRASS_VARIANTS[h] if h < GRASS_VARIANTS.size() else GRASS
			_layer.set_cell(cell, TOWN, atlas)
		"s":
			_layer.set_cell(cell, PROPHETS, SAND)
		"n":
			_layer.set_cell(cell, TOWN, ROAD_TOP)
		"d":
			_layer.set_cell(cell, TOWN, ROAD_BOTTOM)
		"f":
			_layer.set_cell(cell, TOWN, DIRT_FILL)
		_:
			_unresolved_cells += 1
			return
	_painted_cells += 1


## Well-mixed per-cell hash, so scattered grass variants don't line up in diagonals.
static func _hash(x: int, y: int) -> int:
	var h := (x * 374761393 + y * 668265263) & 0xffffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
	return (h ^ (h >> 16)) & 0x7fffffff


func validation_snapshot() -> Dictionary:
	return {
		"layout": layout_name,
		"width": CELL_COLUMNS,
		"height": CELL_ROWS,
		"tile_count": CELL_COLUMNS * CELL_ROWS,
		"tile_size": 16,
		"painted_tile_count": _painted_cells,
		"unresolved_tile_count": _unresolved_cells,
		"error": _load_error,
	}
