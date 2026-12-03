extends SceneTree

## Builds res://art/tiles/terrain/terrain.tres, the shared terrain TileSet for the hub towns and
## the overworld (story 4.2). Rebuild after changing a sheet or the collision tables below:
##   Godot_console.exe --path game --headless --import
##   Godot_console.exe --path game --headless -s res://tools/build_terrain_tileset.gd
##
## Sources (ids are stable — scenes paint with them):
##   0 kenney_tiny_town     Kenney Tiny Town (CC0): grass, dirt roads, trees, houses, fences, props
##   1 kenney_tiny_dungeon  Kenney Tiny Dungeon (CC0): stone walls, floors, sand floor, props
##   2 tiny_dungeon_extras  trunksbomb's Tiny Dungeon Extras (CC0): wall joins; 1 px spacing
##   3 prophets_terrain     in-house (tools/art/draw_prophets_terrain.py): water, coast, rivers,
##                          dunes, hills, mountains, cobbled street
##
## Physics layer 0 is world collision (layer 1), matching the StaticBody2D walls the scenes use.
## Custom data layer "kind" (String) names the in-house terrain kinds.

const OUT := "res://art/tiles/terrain/terrain.tres"
const TILE := Vector2i(16, 16)
const H := 8.0  # half tile

const SOURCES := [
	{"id": 0, "name": "kenney_tiny_town", "path": "res://art/tiles/terrain/kenney_tiny_town.png", "sep": 0},
	{"id": 1, "name": "kenney_tiny_dungeon", "path": "res://art/tiles/terrain/kenney_tiny_dungeon.png", "sep": 0},
	{"id": 2, "name": "tiny_dungeon_extras", "path": "res://art/tiles/terrain/tiny_dungeon_extras.png", "sep": 1},
	{"id": 3, "name": "prophets_terrain", "path": "res://art/tiles/terrain/prophets_terrain.png", "sep": 0},
]


static func _rect(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)])


static func _full() -> PackedVector2Array:
	return _rect(-H, -H, H, H)


## Collision polygons per source, keyed by atlas coords. Tiles not listed are walkable.
## First-pass choices; stories that paint scenes (4.4, 5.1) may refine them.
func _collision_table() -> Dictionary:
	var town := {}
	# Single trees and tree clusters: block the lower half (trunks), canopy overlaps.
	for c in [Vector2i(3, 0), Vector2i(4, 0), Vector2i(3, 1), Vector2i(4, 1), Vector2i(3, 2), Vector2i(4, 2)]:
		town[c] = _rect(-6, 0, 6, H)
	for y in 3:
		for x in range(6, 12):
			town[Vector2i(x, y)] = _rect(-H, -2, H, H)
	# Houses (walls + roofs), fences, castle battlements, well and barrels.
	for y in range(4, 8):
		for x in 8:
			town[Vector2i(x, y)] = _full()
	for y in range(3, 7):
		for x in range(8, 12):
			town[Vector2i(x, y)] = _full()
	for x in range(3, 7):
		town[Vector2i(x, 8)] = _full()
	for c in [Vector2i(8, 8), Vector2i(11, 8), Vector2i(10, 10), Vector2i(11, 10)]:
		town[c] = _rect(-6, -6, 6, 6)

	var dungeon := {}
	# Stone and brick wall faces.
	for x in 5:
		dungeon[Vector2i(x, 3)] = _full()
	for c in [Vector2i(4, 2), Vector2i(6, 0), Vector2i(6, 1), Vector2i(9, 4), Vector2i(10, 4), Vector2i(11, 4)]:
		dungeon[c] = _full()

	var extras := {}
	for y in 8:
		for x in 5:
			extras[Vector2i(x, y)] = _full()

	var prophets := {
		Vector2i(1, 0): _full(),                      # deep water
		Vector2i(5, 0): _rect(-7, -3, 7, 7),          # mountain
		Vector2i(6, 0): _rect(-7, -3, 7, 7),          # snowy mountain
		# Coast 9-slice: block the water side of each piece; open sea blocks fully.
		Vector2i(0, 1): _rect(-3, -3, H, H),
		Vector2i(1, 1): _rect(-H, -3, H, H),
		Vector2i(2, 1): _rect(-H, -3, 3, H),
		Vector2i(0, 2): _rect(-3, -H, H, H),
		Vector2i(1, 2): _full(),
		Vector2i(2, 2): _rect(-H, -H, 3, H),
		Vector2i(0, 3): _rect(-3, -H, H, 3),
		Vector2i(1, 3): _rect(-H, -H, H, 3),
		Vector2i(2, 3): _rect(-H, -H, 3, 3),
		# Inner corners: everything but the sandy corner.
		Vector2i(3, 1): PackedVector2Array([Vector2(-2, -H), Vector2(H, -H), Vector2(H, H), Vector2(-H, H), Vector2(-H, -2), Vector2(-2, -2)]),
		Vector2i(4, 1): PackedVector2Array([Vector2(-H, -H), Vector2(2, -H), Vector2(2, -2), Vector2(H, -2), Vector2(H, H), Vector2(-H, H)]),
		Vector2i(3, 2): PackedVector2Array([Vector2(-H, -H), Vector2(H, -H), Vector2(H, H), Vector2(-2, H), Vector2(-2, 2), Vector2(-H, 2)]),
		Vector2i(4, 2): PackedVector2Array([Vector2(-H, -H), Vector2(H, -H), Vector2(H, 2), Vector2(2, 2), Vector2(2, H), Vector2(-H, H)]),
		# Rivers: block the channel (fords use shallow water 0,0, which is walkable).
		Vector2i(5, 1): _rect(-3, -H, 3, H),
		Vector2i(5, 2): _rect(-H, -3, H, 3),
	}
	return {0: town, 1: dungeon, 2: extras, 3: prophets}


func _kind_table() -> Dictionary:
	return {
		Vector2i(0, 0): "water_shallow", Vector2i(1, 0): "water_deep", Vector2i(2, 0): "sand",
		Vector2i(3, 0): "sand_dunes", Vector2i(4, 0): "hill", Vector2i(5, 0): "mountain",
		Vector2i(6, 0): "mountain_snow",
		Vector2i(0, 1): "coast", Vector2i(1, 1): "coast", Vector2i(2, 1): "coast",
		Vector2i(0, 2): "coast", Vector2i(1, 2): "sea", Vector2i(2, 2): "coast",
		Vector2i(0, 3): "coast", Vector2i(1, 3): "coast", Vector2i(2, 3): "coast",
		Vector2i(3, 1): "coast", Vector2i(4, 1): "coast", Vector2i(3, 2): "coast", Vector2i(4, 2): "coast",
		Vector2i(5, 1): "river", Vector2i(5, 2): "river",
		Vector2i(6, 1): "street",
	}


func _initialize() -> void:
	var ts := TileSet.new()
	ts.tile_size = TILE
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "kind")
	ts.set_custom_data_layer_type(0, TYPE_STRING)

	var collisions := _collision_table()
	var kinds := _kind_table()
	var made := 0
	var blocked := 0

	for spec in SOURCES:
		var tex := load(spec.path) as Texture2D
		if tex == null:
			push_error("build_terrain_tileset: cannot load %s (run --import first)" % spec.path)
			quit(1)
			return
		var img := tex.get_image()
		var src := TileSetAtlasSource.new()
		src.resource_name = spec.name
		src.texture = tex
		src.texture_region_size = TILE
		src.separation = Vector2i(spec.sep, spec.sep)
		ts.add_source(src, spec.id)

		var step: int = TILE.x + int(spec.sep)
		var cols := int((img.get_width() + int(spec.sep)) / step)
		var rows := int((img.get_height() + int(spec.sep)) / step)
		var table: Dictionary = collisions.get(spec.id, {})
		for y in rows:
			for x in cols:
				var region := Rect2i(x * step, y * step, TILE.x, TILE.y)
				if img.get_region(region).is_invisible():
					continue
				var coords := Vector2i(x, y)
				src.create_tile(coords)
				made += 1
				var data := src.get_tile_data(coords, 0)
				if table.has(coords):
					data.add_collision_polygon(0)
					data.set_collision_polygon_points(0, 0, table[coords])
					blocked += 1
				if spec.id == 3 and kinds.has(coords):
					data.set_custom_data("kind", kinds[coords])

	var err := ResourceSaver.save(ts, OUT)
	if err != OK:
		push_error("build_terrain_tileset: save failed (%s)" % error_string(err))
		quit(1)
		return
	print("build_terrain_tileset: wrote %s (%d tiles, %d with collision)" % [OUT, made, blocked])
	quit(0)
