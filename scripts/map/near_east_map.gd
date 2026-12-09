@tool
extends Node2D

## Paints the Near East overworld (story 2.3 whole map; ported from the prototype's story 5.1
## near_east_map.gd) from the generated map data in res://assets/terrain/near_east/
## (tools/map/build_near_east_map.py). Runs in the editor too, so the whole map shows when
## overworld.tscn is opened.
##
## - Ground and Relief are TileMapLayers on the Brown Rock 32 px atlas (terrain_atlas.png). The
##   tileset is built here from the atlas, so no import step is needed.
## - Blocking cells (sea, lakes, open desert, mountains) become merged rectangles on one
##   StaticBody2D, plus walls round the map edge: far fewer shapes than per-tile collision.
## - Sites come from the registry (SiteRegistry, res://scripts/data/sites.json): each is
##   Sites/<PascalId> with a marker, a name and a portal (ScenePortal). No site is ever locked
##   (story 5.4): a site with no place of its own opens the shared blank place.
## - The generated nodes have no owner, so they are never saved into the scene file.

const SCENE_PORTAL := preload("res://scripts/map/scene_portal.gd")
const PORTAL_SIZE := Vector2(24, 24)
const OUTLINE := Color(0.25, 0.15, 0.19, 1)
const LAND_TEXT := Color(1.0, 0.96, 0.84, 1)
const WATER_TEXT := Color(0.86, 0.95, 1.0, 1)
const JONAH_TEXT := Color(1.0, 0.91, 0.38, 1)
const EDGE := 64.0

var _painted_cells := 0
var _blocker_rects := 0


func _ready() -> void:
	paint()


func painted_cells() -> int:
	return _painted_cells


func blocker_rect_count() -> int:
	return _blocker_rects


func paint() -> void:
	var ground := _layer("Ground")
	var relief := _layer("Relief")
	ground.tile_set = _tile_set()
	relief.tile_set = ground.tile_set
	ground.collision_enabled = false
	relief.collision_enabled = false
	_painted_cells = _paint_layer(ground, WorldMap.ground_image())
	_painted_cells += _paint_layer(relief, WorldMap.relief_image())
	_build_blockers()
	_build_sites()
	_build_region_labels()


## The site's node (Sites/<PascalId>), or null.
func site_node(id: String) -> Node2D:
	return get_node_or_null("Sites/%s" % id.to_pascal_case()) as Node2D


func _layer(layer_name: String) -> TileMapLayer:
	var layer := get_node_or_null(layer_name) as TileMapLayer
	if layer == null:
		layer = TileMapLayer.new()
		layer.name = layer_name
		add_child(layer)
	return layer


## Tileset over the Brown Rock atlas: one source, one tile per 32 px cell.
func _tile_set() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(WorldMap.TILE, WorldMap.TILE)
	var atlas := WorldMap.atlas_texture()
	if atlas == null:
		return ts
	var source := TileSetAtlasSource.new()
	source.texture = atlas
	source.texture_region_size = Vector2i(WorldMap.TILE, WorldMap.TILE)
	ts.add_source(source, 0)
	var cols := int(atlas.get_width() / WorldMap.TILE)
	var rows := int(atlas.get_height() / WorldMap.TILE)
	for y in rows:
		for x in cols:
			source.create_tile(Vector2i(x, y))
	return ts


func _paint_layer(layer: TileMapLayer, img: Image) -> int:
	layer.clear()
	if img == null:
		return 0
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if (c.r8 & 0x7F) == 0:
				continue
			layer.set_cell(Vector2i(x, y), 0, Vector2i(c.g8, c.b8))
			n += 1
	return n


## Fresh child holder: generated nodes are rebuilt on each paint.
func _holder(holder_name: String) -> Node:
	var old := get_node_or_null(holder_name)
	if old != null:
		remove_child(old)
		old.free()
	var node := Node2D.new()
	node.name = holder_name
	add_child(node)
	return node


func _build_blockers() -> void:
	var old := get_node_or_null("Blockers")
	if old != null:
		remove_child(old)
		old.free()
	var body := StaticBody2D.new()
	body.name = "Blockers"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var size := WorldMap.size_cells()
	var t := float(WorldMap.TILE)
	# Merge each row's blocked runs, then stack identical runs from row to row.
	var open := {}  # Vector2i(x0, x1) -> start row
	var rects: Array[Rect2] = []
	for y in size.y + 1:
		var runs := {}
		if y < size.y:
			var x := 0
			while x < size.x:
				if WorldMap.is_blocked(Vector2i(x, y)):
					var x0 := x
					while x < size.x and WorldMap.is_blocked(Vector2i(x, y)):
						x += 1
					runs[Vector2i(x0, x)] = true
				else:
					x += 1
		for key in open.keys():
			if not runs.has(key):
				var k := key as Vector2i
				var y0: int = open[key]
				rects.append(Rect2(k.x * t, y0 * t, (k.y - k.x) * t, (y - y0) * t))
				open.erase(key)
		for key in runs.keys():
			if not open.has(key):
				open[key] = y
	var b := WorldMap.bounds_px()
	rects.append(Rect2(b.position.x - EDGE, b.position.y - EDGE, b.size.x + 2 * EDGE, EDGE))
	rects.append(Rect2(b.position.x - EDGE, b.end.y, b.size.x + 2 * EDGE, EDGE))
	rects.append(Rect2(b.position.x - EDGE, b.position.y, EDGE, b.size.y))
	rects.append(Rect2(b.end.x, b.position.y, EDGE, b.size.y))
	for r in rects:
		var shape := RectangleShape2D.new()
		shape.size = r.size
		var cs := CollisionShape2D.new()
		cs.shape = shape
		cs.position = r.get_center()
		body.add_child(cs)
	_blocker_rects = rects.size()


func _label(text: String, size: int, color: Color, outline_size: int = 3) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", OUTLINE)
	label.add_theme_constant_override("outline_size", outline_size)
	label.size = Vector2(240, size + 8)
	return label


func _build_sites() -> void:
	var holder := _holder("Sites")
	holder.z_index = 2
	for id in WorldMap.site_ids():
		var sid := str(id)
		var site := Node2D.new()
		site.name = sid.to_pascal_case()
		site.position = WorldMap.site_position(sid)
		site.set_meta("site_id", sid)
		holder.add_child(site)
		var dot := SiteDot.new()
		dot.name = "Marker"
		dot.kind = SiteRegistry.marker(sid)
		dot.color = JONAH_TEXT if SiteRegistry.group(sid) == "jonah" else LAND_TEXT
		site.add_child(dot)
		var jonah := SiteRegistry.group(sid) == "jonah"
		var label := _label(SiteRegistry.display_name(sid), 10 if jonah else 8,
			JONAH_TEXT if jonah else LAND_TEXT)
		label.name = "Label"
		label.position = Vector2(-label.size.x * 0.5, -14 - label.size.y)
		site.add_child(label)
		if Engine.is_editor_hint():
			continue  # The portal script is game-only.
		site.add_child(_portal(sid))


func _portal(id: String) -> Area2D:
	var portal := Area2D.new()
	portal.name = "Portal"
	portal.collision_layer = 0
	portal.collision_mask = 2
	portal.set_script(SCENE_PORTAL)
	portal.set("target_scene_id", SiteRegistry.scene_id(id))
	portal.set("site_id", id)
	var shape := RectangleShape2D.new()
	shape.size = PORTAL_SIZE
	var cs := CollisionShape2D.new()
	cs.name = "CollisionShape2D"
	cs.shape = shape
	portal.add_child(cs)
	return portal


func _build_region_labels() -> void:
	var holder := _holder("Regions")
	holder.z_index = 1
	for entry in WorldMap.data().get("labels", []):
		var d := entry as Dictionary
		var water := bool(d.get("water", false))
		var label := _label(str(d.text), int(d.size), WATER_TEXT if water else LAND_TEXT, 2)
		label.modulate.a = 0.85
		var tile: Array = d.tile
		var pos := Vector2(float(tile[0]), float(tile[1])) * WorldMap.TILE
		label.position = pos - label.size * 0.5
		holder.add_child(label)


## A site's marker: a square for a town, a ring for a city, a diamond for a port.
class SiteDot:
	extends Node2D

	var kind := "town"
	var color := Color.WHITE

	func _draw() -> void:
		var outline := Color(0.25, 0.15, 0.19, 1)
		match kind:
			"city":
				draw_circle(Vector2.ZERO, 6.0, outline)
				draw_circle(Vector2.ZERO, 4.5, color)
				draw_circle(Vector2.ZERO, 2.0, outline)
			"port":
				var d := PackedVector2Array([
					Vector2(0, -6), Vector2(6, 0), Vector2(0, 6), Vector2(-6, 0),
				])
				draw_colored_polygon(d, outline)
				var inner := PackedVector2Array([
					Vector2(0, -4), Vector2(4, 0), Vector2(0, 4), Vector2(-4, 0),
				])
				draw_colored_polygon(inner, color)
			_:
				draw_rect(Rect2(Vector2(-5, -5), Vector2(10, 10)), outline)
				draw_rect(Rect2(Vector2(-3.5, -3.5), Vector2(7, 7)), color)
