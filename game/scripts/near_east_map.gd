@tool
extends Node2D

## Paints the squashed Near East overworld (story 5.1) from the generated map data
## (tools/map/build_near_east_map.py -> res://data/near_east/). Runs in the editor too, so the
## whole map shows when overworld.tscn is opened.
##
## - Ground and Relief are visual TileMapLayers (terrain TileSet from 4.2), collision off.
## - Blocking cells (sea, lakes, open desert, mountains) become merged rectangles on one
##   StaticBody2D, plus walls round the map edge: far fewer shapes than per-tile collision.
## - Sites come from the registry (SiteRegistry, res://data/sites.json; story 5.2): each is
##   Sites/<PascalId> with a Marker and a Label, plus a Portal (ScenePortal) when it is enterable or
##   a NotYet area (locked_site.gd) when it is locked. Placement comes from WorldMap.

const PORTAL_SCRIPT := preload("res://scripts/scene_portal.gd")
const LOCKED_SCRIPT := preload("res://scripts/locked_site.gd")
const PORTAL_SIZE := Vector2(32, 32)
const LOCKED_TINT := Color(0.82, 0.82, 0.86, 1)
const MARKER_TEX := preload("res://art/props/site_markers.png")
const OUTLINE := Color(0.25, 0.15, 0.19, 1)
const LAND_TEXT := Color(1.0, 0.96, 0.84, 1)
const WATER_TEXT := Color(0.86, 0.95, 1.0, 1)
const JONAH_TEXT := Color(1.0, 0.91, 0.38, 1)
const EDGE := 64.0

@export var repaint_in_editor := false:
	set(value):
		repaint_in_editor = false
		if Engine.is_editor_hint() and is_inside_tree():
			paint()

var _painted_cells := 0
var _blocker_rects := 0


func _ready() -> void:
	paint()


func painted_cells() -> int:
	return _painted_cells


func blocker_rect_count() -> int:
	return _blocker_rects


func paint() -> void:
	var ground := get_node_or_null("Ground") as TileMapLayer
	var relief := get_node_or_null("Relief") as TileMapLayer
	if ground == null or relief == null:
		push_error("near_east_map: needs Ground and Relief TileMapLayer children")
		return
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


## Saved progress when the game runs; registry defaults in the editor.
func _site_state(id: String) -> String:
	var save := get_node_or_null("/root/SaveGame")
	if save != null and save.has_method("site_state"):
		return str(save.call("site_state", id))
	return SiteRegistry.state(id)


func _paint_layer(layer: TileMapLayer, img: Image) -> int:
	layer.clear()
	if img == null:
		return 0
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var src := (c.r8 & 0x7F) - 1
			if src < 0:
				continue
			layer.set_cell(Vector2i(x, y), src, Vector2i(c.g8, c.b8))
			n += 1
	return n


## Fresh child holder: generated nodes are never saved into the scene.
func _holder(holder_name: String, type: String = "Node2D") -> Node:
	var old := get_node_or_null(holder_name)
	if old != null:
		remove_child(old)
		old.free()
	var node: Node = ClassDB.instantiate(type)
	node.name = holder_name
	add_child(node)
	return node


func _build_blockers() -> void:
	var body := _holder("Blockers", "StaticBody2D") as StaticBody2D
	body.collision_layer = 1
	body.collision_mask = 0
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
		var state := _site_state(sid)
		var site := Node2D.new()
		site.name = sid.to_pascal_case()
		site.position = WorldMap.site_position(sid)
		site.set_meta("site_id", sid)
		site.set_meta("site_state", state)
		holder.add_child(site)
		var sprite := Sprite2D.new()
		sprite.name = "Marker"
		sprite.texture = MARKER_TEX
		sprite.hframes = 3
		sprite.frame = SiteRegistry.marker_frame(sid)
		sprite.offset = Vector2(0, -4)
		if state == SiteRegistry.LOCKED:
			sprite.modulate = LOCKED_TINT
		site.add_child(sprite)
		var jonah := SiteRegistry.group(sid) == "jonah"
		var name_text := SiteRegistry.display_name(sid)
		var label := _label(name_text, 10 if jonah else 8, JONAH_TEXT if jonah else LAND_TEXT)
		label.name = "Label"
		label.position = Vector2(-label.size.x * 0.5, -14 - label.size.y)
		site.add_child(label)
		if Engine.is_editor_hint():
			continue  # Portal and NotYet scripts are game-only.
		if state == SiteRegistry.LOCKED:
			var locked := Area2D.new()
			locked.name = "NotYet"
			locked.set_script(LOCKED_SCRIPT)
			locked.call("setup", sid, name_text, SiteRegistry.not_yet_text(sid))
			site.add_child(locked)
		else:
			site.add_child(_portal(sid))


func _portal(id: String) -> Area2D:
	var portal := Area2D.new()
	portal.name = "Portal"
	portal.collision_layer = 0
	portal.collision_mask = 2
	portal.set_script(PORTAL_SCRIPT)
	portal.set("target_scene", SiteRegistry.scene(id))
	portal.set("request_arrival_autosave", true)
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
