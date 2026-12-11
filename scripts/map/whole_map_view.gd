class_name WholeMapView
extends Control

## The whole-map picture (story 5.3; ported from the prototype's whole_map_view.gd). It draws the
## whole Near East at one pixel per tile, with "you are here", every registry site's name and the
## active gate ringed. It lives inside the HUD's map panel (graybox_hud.gd) so the existing M / Esc
## behaviour and MapSafety still decide when it opens. It only shows: no fast travel.

const UiTheme = preload("res://scripts/ui/ui_theme.gd")

const BACKDROP := Color(0.06, 0.07, 0.12, 0.92)
const FRAME := UiTheme.INK
const OUTLINE := UiTheme.INK
const CREAM := Color(1.0, 0.96, 0.84, 1)
const GOLD := Color(1.0, 0.91, 0.38, 1)
const HERE := Color(0.91, 0.27, 0.22, 1)
const WATER_TEXT := Color(0.86, 0.95, 1.0, 1)
const SITE_FONT := 8
const REGION_FONT := 8
## Region labels at least this big on the map (map.json "size") also show here.
const REGION_MIN_SIZE := 10
## Strip kept free at the bottom for the legend line.
const LEGEND_HEIGHT := 22.0

var _picture: TextureRect = null
var _sites: Control = null
var _you: Ring = null
var _gate: Ring = null
var _legend: Label = null
var _site_labels: Dictionary = {}
var _placement_misses := 0
var _scale := 1.0
var _origin := Vector2.ZERO
var _has_you := false
var _you_world := Vector2.ZERO
var _here := ""
var _gate_id := ""


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_build()


func _ready() -> void:
	resized.connect(_layout)
	_layout()


## Set what the picture shows: the player's world position on the overworld (has_you), the site
## the player is at otherwise (here), the gate site ringed, and the legend line.
func refresh(you_world: Vector2, has_you: bool, here_site: String, gate_site: String, legend: String) -> void:
	_you_world = you_world
	_has_you = has_you
	_here = here_site
	_gate_id = gate_site
	_legend.text = legend
	_rebuild()


## The name label of a site in the picture (for tests), or null.
func site_label(id: String) -> Label:
	return _site_labels.get(id, null) as Label


## Site labels that found no free spot (0 when the layout is clean).
func placement_misses() -> int:
	return _placement_misses


## Screen point of a site's dot, for tests and the gate ring.
func site_point(id: String) -> Vector2:
	return _map_point(WorldMap.site_position(id))


func _build() -> void:
	_picture = TextureRect.new()
	_picture.name = "Picture"
	_picture.texture = ImageTexture.create_from_image(WorldMap.overview_image())
	_picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_SCALE
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_picture)

	var frame := ColorRect.new()
	frame.name = "Frame"
	frame.color = FRAME
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	move_child(frame, 0)

	_sites = Control.new()
	_sites.name = "Sites"
	_sites.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sites)

	_gate = Ring.new()
	_gate.name = "ActiveGate"
	_gate.color = GOLD
	_gate.radius = 6.0
	add_child(_gate)

	_you = Ring.new()
	_you.name = "YouAreHere"
	_you.color = HERE
	_you.radius = 4.0
	_you.filled = true
	add_child(_you)

	_legend = Label.new()
	_legend.name = "Legend"
	_legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_text(_legend, UiTheme.SIZE_WORLD, UiTheme.INK)
	_legend.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_legend.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_legend)


func _layout() -> void:
	if _picture == null:
		return
	var tex_size := Vector2(WorldMap.overview_image().get_size())
	const FRAME_PAD := 2.0
	var area := Vector2(maxf(size.x - FRAME_PAD * 2.0, 1.0), maxf(size.y - LEGEND_HEIGHT - FRAME_PAD * 2.0, 1.0))
	_scale = minf(area.x / tex_size.x, area.y / tex_size.y)
	var picture_size := tex_size * _scale
	_origin = Vector2(
		floorf(FRAME_PAD + (area.x - picture_size.x) * 0.5),
		floorf(FRAME_PAD + (area.y - picture_size.y) * 0.5),
	)
	_picture.position = _origin
	_picture.size = picture_size
	var frame := get_node_or_null("Frame") as ColorRect
	if frame != null:
		frame.position = _origin - Vector2(FRAME_PAD, FRAME_PAD)
		frame.size = picture_size + Vector2(FRAME_PAD * 2.0, FRAME_PAD * 2.0)
	_legend.position = Vector2(0, size.y - LEGEND_HEIGHT)
	_legend.size = Vector2(size.x, LEGEND_HEIGHT)
	_rebuild()


func _map_point(world_pos: Vector2) -> Vector2:
	return _origin + world_pos / WorldMap.TILE * _scale


func _rebuild() -> void:
	if _sites == null:
		return
	for child in _sites.get_children():
		_sites.remove_child(child)
		child.queue_free()
	_site_labels.clear()
	_placement_misses = 0

	_you.visible = _has_you or not _here.is_empty()
	if _has_you:
		_you.position = _map_point(_you_world)
	elif not _here.is_empty() and SiteRegistry.has_site(_here):
		_you.position = _map_point(WorldMap.site_position(_here))
	else:
		_you.visible = false
	_gate.visible = SiteRegistry.has_site(_gate_id)
	if _gate.visible:
		_gate.position = _map_point(WorldMap.site_position(_gate_id))

	# Dots first, so no label covers a site; then names, most important first.
	var taken: Array[Rect2] = []
	var points := {}
	for id in WorldMap.site_ids():
		var sid := str(id)
		var p := _map_point(WorldMap.site_position(sid)).round()
		points[sid] = p
		_sites.add_child(_dot(p, CREAM))
		taken.append(Rect2(p - Vector2(2, 2), Vector2(5, 5)))
	if _you.visible:
		taken.append(Rect2(_you.position - Vector2(5, 5), Vector2(10, 10)))
	if _gate.visible:
		taken.append(Rect2(_gate.position - Vector2(8, 8), Vector2(16, 16)))
	var bounds := Rect2(_origin, Vector2(WorldMap.overview_image().get_size()) * _scale)
	for sid in _label_order():
		var label := _text(SiteRegistry.display_name(sid), SITE_FONT,
			GOLD if SiteRegistry.group(sid) == "jonah" else CREAM)
		label.name = "Label_%s" % sid
		_sites.add_child(label)
		var rect := _place(label, points[sid], taken, bounds)
		if rect.size == Vector2.ZERO and sid == _gate_id:
			rect = _place(label, points[sid], taken, bounds, 9.0)  # clear of the gate ring
		if rect.size == Vector2.ZERO:
			_placement_misses += 1
			rect = Rect2(points[sid] + Vector2(4, -label.size.y * 0.5), label.size)
		label.position = rect.position
		taken.append(_ink(rect))
		_site_labels[sid] = label

	# Big region names where they fit.
	for entry in WorldMap.data().get("labels", []):
		var d := entry as Dictionary
		if int(d.get("size", 0)) < REGION_MIN_SIZE:
			continue
		var label := _text(str(d.text), REGION_FONT,
			WATER_TEXT if bool(d.get("water", false)) else CREAM)
		label.modulate.a = 0.7
		var tile: Array = d.tile
		var centre := _origin + Vector2(float(tile[0]), float(tile[1])) * _scale
		var rect := Rect2(centre - label.size * 0.5, label.size)
		if _free(_ink(rect), taken) and bounds.encloses(_ink(rect)):
			label.position = rect.position
			_sites.add_child(label)
			taken.append(_ink(rect))
		else:
			label.free()


func _label_order() -> Array:
	var order := []
	for id in WorldMap.site_ids():
		var sid := str(id)
		var rank := 2
		if sid == _gate_id:
			rank = 0
		elif SiteRegistry.group(sid) == "jonah":
			rank = 1
		order.append([rank, order.size(), sid])
	order.sort_custom(func(a: Array, b: Array) -> bool:
		return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	return order.map(func(e: Array) -> String: return e[2])


## First free spot round the dot: right, left, above, below, then the diagonals. Empty if none.
func _place(label: Label, p: Vector2, taken: Array[Rect2], bounds: Rect2, gap: float = 4.0) -> Rect2:
	var s := label.size
	var spots := [
		Vector2(p.x + gap, p.y - s.y * 0.5),
		Vector2(p.x - gap - s.x, p.y - s.y * 0.5),
		Vector2(p.x - s.x * 0.5, p.y - gap - s.y + 2.0),
		Vector2(p.x - s.x * 0.5, p.y + gap - 2.0),
		Vector2(p.x + gap - 1.0, p.y - s.y + 1.0),
		Vector2(p.x - s.x - gap + 1.0, p.y - s.y + 1.0),
		Vector2(p.x + gap - 1.0, p.y - 1.0),
		Vector2(p.x - s.x - gap + 1.0, p.y - 1.0),
	]
	for spot in spots:
		var rect := Rect2((spot as Vector2).round(), s)
		var ink := _ink(rect)
		if bounds.encloses(ink) and _free(ink, taken):
			return rect
	return Rect2()


## The part of a label box the letters cover (Label boxes carry a little padding top and bottom).
func _ink(rect: Rect2) -> Rect2:
	return Rect2(rect.position + Vector2(0, 2), rect.size - Vector2(0, 3))


func _free(rect: Rect2, taken: Array[Rect2]) -> bool:
	for other in taken:
		if rect.intersects(other):
			return false
	return true


func _dot(p: Vector2, color: Color) -> Control:
	var outer := ColorRect.new()
	outer.color = OUTLINE
	outer.position = p - Vector2(2, 2)
	outer.size = Vector2(5, 5)
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner := ColorRect.new()
	inner.color = color
	inner.position = Vector2(1, 1)
	inner.size = Vector2(3, 3)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(inner)
	return outer


func _text(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", OUTLINE)
	label.add_theme_constant_override("outline_size", 3)
	label.size = label.get_minimum_size()
	return label


## A ring (optionally with a dot in it), drawn round its own origin.
class Ring:
	extends Control

	var color := Color.WHITE
	var radius := 5.0
	var filled := false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2.ZERO

	func _draw() -> void:
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, Color(0.25, 0.15, 0.19, 1), 3.0)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, color, 1.5)
		if filled:
			draw_circle(Vector2.ZERO, radius * 0.45, color)
