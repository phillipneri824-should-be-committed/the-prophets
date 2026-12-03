extends CanvasLayer

## Whole-map view on the overworld (story 5.3): the map key (M, or the gamepad Back button) opens
## the whole Near East at one pixel per tile, with "you are here", every registry site's name and
## the active gate ringed. The map key or Esc closes it straight back to walking.
##
## Opens only on the overworld (this node lives in overworld.tscn), never while the game is paused
## (pause menu, dialogue) and never with a dialogue open. While it is open the tree is paused so the
## player stands still; nothing is saved. Esc is routed here by pause_menu.gd. No fast travel and
## no quiz: it only shows.

const OVERVIEW := preload("res://data/near_east/overview.png")
const VIEW := Vector2(640, 360)
const MARGIN_Y := 10.0
const BACKDROP := Color(0.06, 0.07, 0.12, 0.9)
const FRAME := Color(0.25, 0.15, 0.19, 1)
const OUTLINE := Color(0.25, 0.15, 0.19, 1)
const CREAM := Color(1.0, 0.96, 0.84, 1)
const GOLD := Color(1.0, 0.91, 0.38, 1)
const HERE := Color(0.91, 0.27, 0.22, 1)
const LOCKED_DOT := Color(0.62, 0.64, 0.7, 1)
const WATER_TEXT := Color(0.86, 0.95, 1.0, 1)
const SITE_FONT := 8
const REGION_FONT := 8
## Region labels at least this big on the map (map.json "size") also show here.
const REGION_MIN_SIZE := 10

var _open := false
var _time := 0.0
var _scale := 1.0
var _origin := Vector2.ZERO
var _sites: Control = null
var _you: Ring = null
var _gate: Ring = null
var _gate_label: Label = null
var _charge_label: Label = null
var _site_labels: Dictionary = {}
var _placement_misses := 0


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build()


func is_open() -> bool:
	return _open


## True when the view may open now: walking on the overworld, nothing paused, no dialogue.
func can_open() -> bool:
	if get_tree().paused:
		return false
	var scene := get_parent()
	if scene == null or scene.get_node_or_null("Player") == null:
		return false
	var dialogue := scene.get_node_or_null("DialogueUI")
	if dialogue != null and dialogue.has_method("is_open") and bool(dialogue.call("is_open")):
		return false
	return true


func open_map() -> bool:
	if _open or not can_open():
		return false
	_refresh()
	_open = true
	visible = true
	get_tree().paused = true
	return true


func close_map() -> void:
	if not _open:
		return
	_open = false
	visible = false
	get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("map") or event.is_echo():
		return
	if _open:
		close_map()
		get_viewport().set_input_as_handled()
	elif open_map():
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not _open:
		return
	_time += delta
	var pulse := 0.5 + 0.5 * sin(_time * TAU * 1.2)
	_you.modulate.a = 0.55 + 0.45 * pulse
	_gate.scale = Vector2.ONE * (1.0 + 0.25 * pulse)


## Map-view point (screen pixels) for a world position.
func map_point(world_pos: Vector2) -> Vector2:
	return _origin + world_pos / WorldMap.TILE * _scale


func you_are_here_point() -> Vector2:
	return _you.position


func gate_point() -> Vector2:
	return _gate.position


func gate_site() -> String:
	return SaveGame.active_gate_id()


## The name label of a site in the view (for smokes), or null.
func site_label(id: String) -> Label:
	return _site_labels.get(id, null) as Label


## Site labels that found no free spot and overlap something (0 when the layout is clean).
func placement_misses() -> int:
	return _placement_misses


func map_rect() -> Rect2:
	return Rect2(_origin, Vector2(OVERVIEW.get_size()) * _scale)


func _build() -> void:
	var tex_size := Vector2(OVERVIEW.get_size())
	_scale = minf((VIEW.y - 2.0 * MARGIN_Y) / tex_size.y, (VIEW.x - 200.0) / tex_size.x)
	var size := tex_size * _scale
	_origin = Vector2(floorf((VIEW.x - size.x) * 0.5), floorf((VIEW.y - size.y) * 0.5))

	var root := Control.new()
	root.name = "Root"
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.size = VIEW
	add_child(root)

	var backdrop := ColorRect.new()
	backdrop.name = "Backdrop"
	backdrop.color = BACKDROP
	backdrop.size = VIEW
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(backdrop)

	var frame := ColorRect.new()
	frame.name = "Frame"
	frame.color = FRAME
	frame.position = _origin - Vector2(2, 2)
	frame.size = size + Vector2(4, 4)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(frame)

	var picture := TextureRect.new()
	picture.name = "Picture"
	picture.texture = OVERVIEW
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.stretch_mode = TextureRect.STRETCH_SCALE
	picture.position = _origin
	picture.size = size
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(picture)

	_sites = Control.new()
	_sites.name = "Sites"
	_sites.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_sites)

	_gate = Ring.new()
	_gate.name = "ActiveGate"
	_gate.color = GOLD
	_gate.radius = 6.0
	root.add_child(_gate)

	_you = Ring.new()
	_you.name = "YouAreHere"
	_you.color = HERE
	_you.radius = 4.0
	_you.filled = true
	root.add_child(_you)

	_build_legend(root)


func _build_legend(root: Control) -> void:
	var legend := VBoxContainer.new()
	legend.name = "Legend"
	legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	legend.position = Vector2(8, 12)
	legend.custom_minimum_size = Vector2(_origin.x - 16.0, 0)
	legend.add_theme_constant_override("separation", 4)
	root.add_child(legend)
	legend.add_child(_text("The Near East", 10, GOLD))
	legend.add_child(_key_row(HERE, true, "You are here"))
	var gate_row := _key_row(GOLD, false, "")
	_gate_label = gate_row.get_child(1) as Label
	legend.add_child(gate_row)
	_charge_label = _text("", 8, CREAM)
	_charge_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_charge_label.custom_minimum_size = Vector2(_origin.x - 16.0, 0)
	legend.add_child(_charge_label)
	var hint := _text("M or Esc: close", 8, LOCKED_DOT)
	legend.add_child(hint)


func _key_row(color: Color, filled: bool, text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	var swatch := Control.new()
	swatch.custom_minimum_size = Vector2(12, 12)
	swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ring := Ring.new()
	ring.color = color
	ring.radius = 4.0
	ring.filled = filled
	ring.position = Vector2(6, 6)
	swatch.add_child(ring)
	row.add_child(swatch)
	row.add_child(_text(text, 8, CREAM))
	return row


func _refresh() -> void:
	for child in _sites.get_children():
		_sites.remove_child(child)
		child.queue_free()
	_site_labels.clear()
	_placement_misses = 0

	var gate := SaveGame.active_gate_id()
	var player := get_parent().get_node_or_null("Player") as Node2D
	_you.position = map_point(player.global_position) if player != null else _origin
	_gate.position = map_point(WorldMap.site_position(gate))
	_gate.visible = SiteRegistry.has_site(gate)
	_gate_label.text = "Go to %s" % SiteRegistry.display_name(gate) if _gate.visible else ""
	var charge := SaveGame.charge()
	_charge_label.text = charge
	_charge_label.visible = not charge.is_empty()

	# Dots first, so no label covers a site; then names, most important first.
	var taken: Array[Rect2] = []
	var points := {}
	for id in WorldMap.site_ids():
		var sid := str(id)
		var p := map_point(WorldMap.site_position(sid)).round()
		points[sid] = p
		var locked := SaveGame.site_state(sid) == SiteRegistry.LOCKED
		_sites.add_child(_dot(p, LOCKED_DOT if locked else CREAM))
		taken.append(Rect2(p - Vector2(2, 2), Vector2(5, 5)))
	taken.append(Rect2(_you.position - Vector2(5, 5), Vector2(10, 10)))
	if _gate.visible:
		taken.append(Rect2(_gate.position - Vector2(8, 8), Vector2(16, 16)))
	var bounds := map_rect()
	for sid in _label_order(gate):
		var label := _text(SiteRegistry.display_name(sid), SITE_FONT,
			GOLD if SiteRegistry.group(sid) == "jonah" else CREAM)
		label.name = "Label_%s" % sid
		_sites.add_child(label)
		var rect := _place(label, points[sid], taken, bounds)
		if rect.size == Vector2.ZERO and sid == gate:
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
		var label := _text(str(d.text), REGION_FONT, WATER_TEXT if bool(d.get("water", false)) else CREAM)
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


func _label_order(gate: String) -> Array:
	var order := []
	for id in WorldMap.site_ids():
		var sid := str(id)
		var rank := 3
		if sid == gate:
			rank = 0
		elif SaveGame.site_state(sid) != SiteRegistry.LOCKED:
			rank = 1
		elif SiteRegistry.group(sid) == "jonah":
			rank = 2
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


func _text(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size)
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

	func _draw() -> void:
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, Color(0.25, 0.15, 0.19, 1), 3.0)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, color, 1.5)
		if filled:
			draw_circle(Vector2.ZERO, radius * 0.45, color)
