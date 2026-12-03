extends SceneTree

## Headless smoke: the shared terrain TileSet (story 4.2) loads on the 16 px grid with its four
## sources; blocking tiles (deep water, open sea, mountains, walls) stop a top-down player while
## grass, sand, dirt roads and shallow fords stay walkable; every pack has its license and credit.
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_art.gd

const TILESET := "res://art/tiles/terrain/terrain.tres"
const TOWN := 0
const DUNGEON := 1
const EXTRAS := 2
const PROPHETS := 3

const LICENSES := [
	"res://art/packs/kenney_tiny_town/License.txt",
	"res://art/packs/kenney_tiny_dungeon/License.txt",
	"res://art/packs/tiny_dungeon_extras/LICENSE.txt",
]


func _initialize() -> void:
	call_deferred("_run")


func _run():
	await process_frame
	var ts := load(TILESET) as TileSet
	if ts == null:
		return _fail("cannot load %s" % TILESET)
	if ts.tile_size != Vector2i(16, 16):
		return _fail("tile size should be 16x16, got %s" % ts.tile_size)
	for id in [TOWN, DUNGEON, EXTRAS, PROPHETS]:
		if not ts.has_source(id):
			return _fail("missing source %d" % id)
	if ts.get_physics_layers_count() < 1 or ts.get_physics_layer_collision_layer(0) != 1:
		return _fail("physics layer 0 should collide on layer 1")

	# Collision table spot checks: blocking vs walkable.
	var blocking := [
		[PROPHETS, Vector2i(1, 0), "deep water"],
		[PROPHETS, Vector2i(1, 2), "open sea"],
		[PROPHETS, Vector2i(5, 0), "mountain"],
		[TOWN, Vector2i(0, 4), "house wall"],
		[DUNGEON, Vector2i(0, 3), "stone wall"],
		[EXTRAS, Vector2i(0, 0), "wall join"],
	]
	var walkable := [
		[TOWN, Vector2i(0, 0), "grass"],
		[TOWN, Vector2i(1, 2), "dirt road"],
		[PROPHETS, Vector2i(2, 0), "sand"],
		[PROPHETS, Vector2i(0, 0), "shallow ford"],
		[PROPHETS, Vector2i(4, 0), "hill"],
		[PROPHETS, Vector2i(6, 1), "cobbled street"],
	]
	for b in blocking:
		if _polygons(ts, b[0], b[1]) == 0:
			return _fail("%s should have collision" % b[2])
	for w in walkable:
		if _polygons(ts, w[0], w[1]) != 0:
			return _fail("%s should be walkable" % w[2])
	var src := ts.get_source(PROPHETS) as TileSetAtlasSource
	if str(src.get_tile_data(Vector2i(1, 0), 0).get_custom_data("kind")) != "water_deep":
		return _fail("deep water should carry kind=water_deep")

	# Physics: a top-down player walking east stops at deep water and mountains, crosses grass.
	if not await _walk_case(ts, [PROPHETS, Vector2i(1, 0)], true, "deep water"):
		return
	if not await _walk_case(ts, [PROPHETS, Vector2i(5, 0)], true, "mountain"):
		return
	if not await _walk_case(ts, [TOWN, Vector2i(0, 4)], true, "house wall"):
		return
	if not await _walk_case(ts, [TOWN, Vector2i(0, 0)], false, "grass"):
		return

	for path in LICENSES:
		var f := FileAccess.open(path, FileAccess.READ)
		if f == null or not ("CC0" in f.get_as_text() or "publicdomain/zero" in f.get_as_text()):
			return _fail("license missing or not CC0: %s" % path)
	var credits_path := ProjectSettings.globalize_path("res://").path_join("../CREDITS.md").simplify_path()
	var credits := FileAccess.open(credits_path, FileAccess.READ)
	if credits == null:
		return _fail("CREDITS.md missing at repo root")
	var text := credits.get_as_text()
	for needle in ["Tiny Town", "Tiny Dungeon", "Tiny Dungeon Extras", "trunksbomb", "Kenney"]:
		if not needle in text:
			return _fail("CREDITS.md should mention %s" % needle)

	print("smoke_verify_art: OK (16px TileSet, 4 sources, blocking vs walkable, licenses + credits)")
	quit(0)


func _polygons(ts: TileSet, source_id: int, coords: Vector2i) -> int:
	var src := ts.get_source(source_id) as TileSetAtlasSource
	if src == null or not src.has_tile(coords):
		return -1
	return src.get_tile_data(coords, 0).get_collision_polygons_count(0)


## Paint a 6-tile row of grass with the probe tile in column 4, walk east from column 1.
func _walk_case(ts: TileSet, probe: Array, should_block: bool, label: String) -> bool:
	var root := Node2D.new()
	get_root().add_child(root)
	var layer := TileMapLayer.new()
	layer.tile_set = ts
	root.add_child(layer)
	for x in 8:
		for y in range(-1, 2):
			layer.set_cell(Vector2i(x, y), TOWN, Vector2i(0, 0))
	for y in range(-1, 2):
		layer.set_cell(Vector2i(4, y), probe[0], probe[1])

	var player := (load("res://scenes/player.tscn") as PackedScene).instantiate() as CharacterBody2D
	player.set("top_down", true)
	root.add_child(player)
	# Feet at the middle row (y 0..16), body centred around y = 8 + 11 - 11.
	player.global_position = Vector2(24, 19)
	await physics_frame
	await physics_frame

	Input.action_press(&"move_right")
	for _i in 90:
		await physics_frame
	Input.action_release(&"move_right")

	var probe_left := 4 * 16.0
	var x := player.global_position.x
	root.queue_free()
	await process_frame
	if should_block and x > probe_left:
		_fail("%s should stop the player (x=%s, tile starts at %s)" % [label, x, probe_left])
		return false
	if not should_block and x <= probe_left + 16.0:
		_fail("%s should let the player through (x=%s)" % [label, x])
		return false
	return true


func _fail(msg: String) -> bool:
	Input.action_release(&"move_right")
	push_error("smoke_verify_art: %s" % msg)
	quit(1)
	return false
