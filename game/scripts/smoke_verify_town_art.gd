extends SceneTree

## Headless smoke (story 4.4; Gath-hepher since 6.1): the towns are dressed with the shared TileSet and the
## in-house props; the two towns differ through town_id; Harbor Friend has an idle sprite and the
## harmless react; the campfire flame animates; the town pattern's colliders are still in place.
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_town_art.gd

const TOWNS := {
	"res://scenes/town_joppa.tscn": "joppa",
	"res://scenes/town_jerusalem.tscn": "jerusalem",
	"res://scenes/town_gath_hepher.tscn": "gath_hepher",
}
## Quiet towns (story 6.1): the hub layout without Harbor Friend or the east adventure exit.
const QUIET := ["res://scenes/town_gath_hepher.tscn"]
const PROPHETS := 3
const COBBLES := Vector2i(6, 1)
## Colliders the hub pattern relies on (C4): node path -> collision shape size.
const COLLIDERS := {
	"World/TopWall": Vector2(800, 16),
	"World/BottomWall": Vector2(800, 16),
	"World/LeftWall": Vector2(16, 500),
	"World/RightWall": Vector2(16, 500),
	"World/TentA": Vector2(48, 32),
	"World/TentB": Vector2(48, 32),
	"World/TentC": Vector2(48, 32),
	"World/Campfire": Vector2(20, 20),
	"World/SupplyCrate": Vector2(28, 20),
}


func _initialize() -> void:
	call_deferred("_run")


func _run():
	await process_frame
	_clear_autosave()
	var street := {}
	var tents := {}
	for path in TOWNS:
		var town := await _mount(path)
		if town == null:
			return _fail("%s: did not load" % path)
		if not _check_town(town, path):
			return
		var ground := town.get_node("Tiles/Ground") as TileMapLayer
		street[path] = ground.get_cell_atlas_coords(Vector2i(10, 15)) if ground.get_cell_source_id(Vector2i(10, 15)) == PROPHETS else Vector2i(-1, -1)
		tents[path] = (town.get_node("World/TentA/Sprite") as Sprite2D).region_rect
		if path in QUIET:
			if town.get_node_or_null("World/HarborFriend") != null or town.get_node_or_null("World/ExitLandmark") != null:
				return _fail("%s: a quiet town has no Harbor Friend or adventure exit" % path)
			continue
		if not await _check_harbor_friend(town, path):
			return

	# The towns differ lightly through town_id (R4).
	if street["res://scenes/town_joppa.tscn"] != COBBLES:
		return _fail("Joppa's street should be cobbles")
	if street["res://scenes/town_jerusalem.tscn"] == COBBLES:
		return _fail("Jerusalem's street should be a dirt road, not cobbles")
	if tents["res://scenes/town_joppa.tscn"] == tents["res://scenes/town_jerusalem.tscn"]:
		return _fail("towns should use different tent canvas")

	_clear_autosave()
	print("smoke_verify_town_art: OK (tiles + palisade, props, campfire anim, Harbor Friend idle/react, colliders intact)")
	quit(0)


func _check_town(town: Node, path: String) -> bool:
	var ground := town.get_node_or_null("Tiles/Ground") as TileMapLayer
	var fence := town.get_node_or_null("Tiles/Palisade") as TileMapLayer
	if ground == null or fence == null:
		return _fail("%s: missing Tiles/Ground or Tiles/Palisade" % path)
	if ground.get_used_cells().size() != 50 * 31:
		return _fail("%s: ground should cover 50x31 tiles, has %d" % [path, ground.get_used_cells().size()])
	if fence.get_used_cells().size() < 150:
		return _fail("%s: palisade looks unpainted" % path)
	if ground.collision_enabled or fence.collision_enabled:
		return _fail("%s: tile layers must stay visual only (colliders live on the bodies)" % path)

	# No placeholder rects left in the world.
	for node in town.get_node("World").find_children("*", "ColorRect", true, false):
		return _fail("%s: placeholder ColorRect left at %s" % [path, town.get_path_to(node)])
	for p in ["World/TentA/Sprite", "World/TentB/Sprite", "World/TentC/Sprite",
			"World/SupplyCrate/Chest", "World/SupplyCrate/Barrel",
			"World/OverworldLandmark/Gate"]:
		if not town.get_node_or_null(p) is Sprite2D:
			return _fail("%s: %s should be a Sprite2D" % [path, p])
	var flame := town.get_node_or_null("World/Campfire/Flame") as AnimatedSprite2D
	if flame == null or not flame.is_playing() or flame.sprite_frames.get_frame_count(&"default") < 3:
		return _fail("%s: campfire flame should animate (3+ frames)" % path)

	if not (path in QUIET) and not town.get_node_or_null("World/ExitLandmark/Gate") is Sprite2D:
		return _fail("%s: World/ExitLandmark/Gate should be a Sprite2D" % path)
	for body_path in COLLIDERS:
		var shape := town.get_node_or_null("%s/CollisionShape2D" % body_path) as CollisionShape2D
		var rect := shape.shape as RectangleShape2D if shape != null else null
		if rect == null or rect.size != COLLIDERS[body_path] or shape.disabled:
			return _fail("%s: collider %s changed" % [path, body_path])
	return true


func _check_harbor_friend(town: Node, path: String) -> bool:
	var npc := town.get_node_or_null("World/HarborFriend")
	if npc == null:
		return _fail("%s: Harbor Friend missing" % path)
	var sprite := npc.get_node_or_null("Sprite") as AnimatedSprite2D
	if sprite == null:
		return _fail("%s: Harbor Friend should have an AnimatedSprite2D" % path)
	for n in ["Body", "Head"]:
		if npc.get_node_or_null(n) != null:
			return _fail("%s: Harbor Friend placeholder %s left" % [path, n])
	if String(sprite.animation) != "idle_down" or not sprite.is_playing():
		return _fail("%s: Harbor Friend should idle (got %s)" % [path, sprite.animation])
	if sprite.sprite_frames.get_frame_count(&"idle_down") < 2 or sprite.sprite_frames.get_frame_count(&"react") < 2:
		return _fail("%s: Harbor Friend needs idle 2+ and react 2+ frames" % path)
	npc.call("react_to_hit")
	await physics_frame
	if String(sprite.animation) != "react":
		return _fail("%s: a light hit should play react (got %s)" % [path, sprite.animation])
	for _i in 40:
		await physics_frame
	if String(sprite.animation) != "idle_down":
		return _fail("%s: Harbor Friend should return to idle after react" % path)
	return true


func _mount(path: String) -> Node:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	if change_scene_to_file(path) != OK:
		return null
	await process_frame
	await process_frame
	await physics_frame
	return current_scene


func _clear_autosave() -> void:
	var save := get_root().get_node_or_null("SaveGame")
	if save == null:
		return
	var autosave_path: String = save.get("AUTOSAVE_PATH")
	if FileAccess.file_exists(autosave_path):
		DirAccess.remove_absolute(autosave_path)


func _fail(msg: String) -> bool:
	push_error("smoke_verify_town_art: %s" % msg)
	quit(1)
	return false
