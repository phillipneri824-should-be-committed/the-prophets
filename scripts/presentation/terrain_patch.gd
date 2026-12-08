extends Node2D

@export_enum("town", "arena") var layout_name := "town"

const CONTRACT_PATH := "res://assets/visual_foundation/contract.json"
const TILE_SIZE := 32.0

var _textures: Dictionary = {}
var _layout: Array = []
var _layout_width := 0
var _layout_height := 0
var _load_error := ""
var _unresolved_tiles := 0


func _ready() -> void:
	var file := FileAccess.open(CONTRACT_PATH, FileAccess.READ)
	if file == null:
		_load_error = "could not open visual foundation contract"
		queue_redraw()
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		_load_error = "visual foundation contract is not an object"
		queue_redraw()
		return
	var contract: Dictionary = parsed
	var layouts: Dictionary = contract.get("layouts", {})
	if not layouts.has(layout_name):
		_load_error = "visual foundation layout '%s' does not exist" % layout_name
		queue_redraw()
		return
	var layout: Dictionary = layouts[layout_name]
	_layout = layout.get("tiles", [])
	_layout_width = int(layout.get("width", 0))
	_layout_height = int(layout.get("height", 0))
	if _layout_width <= 0 or _layout_height <= 0:
		_load_error = "visual foundation layout '%s' has invalid dimensions" % layout_name
		queue_redraw()
		return
	if _layout.size() != _layout_width * _layout_height:
		_load_error = "visual foundation layout '%s' tile count does not match dimensions" % layout_name
		queue_redraw()
		return
	var assets: Dictionary = contract.get("assets", {})
	for asset_name in assets:
		var texture := load(
			"res://assets/visual_foundation/%s" % str(assets[asset_name])
		) as Texture2D
		if texture != null:
			_textures[str(asset_name)] = texture
	for tile in _layout:
		if tile == null:
			continue
		var asset_name := str(tile)
		if not asset_name.is_empty() and not _textures.has(asset_name):
			_unresolved_tiles += 1
	if _unresolved_tiles > 0:
		_load_error = "visual foundation layout '%s' has %d unresolved tiles" % [
			layout_name,
			_unresolved_tiles,
		]
	queue_redraw()


func _draw() -> void:
	if not _load_error.is_empty():
		draw_string(
			ThemeDB.fallback_font,
			Vector2(8, 24),
			_load_error,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1.0,
			12,
			Color.WHITE
		)
		return
	for index in _layout.size():
		if _layout[index] == null:
			continue
		var asset_name: StringName = str(_layout[index])
		if asset_name.is_empty():
			continue
		if not _textures.has(asset_name):
			return
		var x := index % _layout_width
		var y := index / _layout_width
		draw_texture(_textures[asset_name], Vector2(x * TILE_SIZE, y * TILE_SIZE))


func validation_snapshot() -> Dictionary:
	return {
		"layout": layout_name,
		"width": _layout_width,
		"height": _layout_height,
		"tile_count": _layout.size(),
		"loaded_texture_count": _textures.size(),
		"unresolved_tile_count": _unresolved_tiles,
		"error": _load_error,
	}
