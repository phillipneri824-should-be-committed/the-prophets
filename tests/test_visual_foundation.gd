extends RefCounted

const PLAYER_SCENES := [
	"res://scenes/graybox/top_down_player.tscn",
	"res://scenes/graybox/side_scroll_player.tscn",
	"res://scenes/graybox/target_actor.tscn",
]


func test_terrain_layouts_load_all_sources() -> Dictionary:
	var failures: Array[String] = []
	for scene_path in [
		"res://scenes/graybox/top_down_town.tscn",
		"res://scenes/graybox/side_scroll_arena.tscn",
	]:
		var packed := load(scene_path) as PackedScene
		var instance := packed.instantiate()
		Engine.get_main_loop().root.add_child(instance)
		await Engine.get_main_loop().process_frame
		var snapshot: Dictionary = instance.get_node("TerrainFoundation").validation_snapshot()
		if snapshot.get("error", "") != "":
			failures.append("%s: %s" % [scene_path, snapshot["error"]])
		if int(snapshot.get("width", 0)) != 20 or int(snapshot.get("height", 0)) != 12:
			failures.append("%s: invalid layout dimensions %s" % [scene_path, snapshot])
		if int(snapshot.get("tile_count", 0)) != 240:
			failures.append("%s: expected 240 layout cells, got %s" % [scene_path, snapshot])
		if int(snapshot.get("loaded_texture_count", 0)) != 25:
			failures.append("%s: expected 25 loaded textures, got %s" % [scene_path, snapshot])
		if int(snapshot.get("unresolved_tile_count", -1)) != 0:
			failures.append("%s: unresolved layout tile %s" % [scene_path, snapshot])
		instance.queue_free()
		await Engine.get_main_loop().process_frame
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}


func test_actor_visual_and_collision_contact_share_root() -> Dictionary:
	var failures: Array[String] = []
	for scene_path in PLAYER_SCENES:
		var packed := load(scene_path) as PackedScene
		if packed == null:
			failures.append("%s did not load" % scene_path)
			continue
		var instance := packed.instantiate()
		Engine.get_main_loop().root.add_child(instance)
		await Engine.get_main_loop().process_frame
		var visual := instance.get_node("Visual") as AnimatedSprite2D
		var collision := instance.get_node("CollisionShape2D") as CollisionShape2D
		var shape := collision.shape as RectangleShape2D
		if visual == null or visual.sprite_frames == null:
			failures.append("%s: visual is not an AnimatedSprite2D with SpriteFrames" % scene_path)
		else:
			var frame_tex := visual.sprite_frames.get_frame_texture(visual.animation, 0)
			if frame_tex == null:
				failures.append("%s: missing frame 0 for animation %s" % [scene_path, visual.animation])
			elif not is_equal_approx(visual.position.y + visual.offset.y + frame_tex.get_size().y / 2.0, 0.0):
				failures.append("%s: visual feet contact is %s + %s + %s" % [
					scene_path,
					visual.position.y,
					visual.offset.y,
					frame_tex.get_size().y / 2.0,
				])
		if collision == null or shape == null:
			failures.append("%s: collision is not a RectangleShape2D" % scene_path)
		elif not is_equal_approx(collision.position.y + shape.size.y / 2.0, 0.0):
			failures.append("%s: collision contact is %s + %s" % [
				scene_path,
				collision.position.y,
				shape.size.y,
			])
		instance.queue_free()
		await Engine.get_main_loop().process_frame
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}


func test_target_kind_uses_distinct_readable_source() -> Dictionary:
	var failures: Array[String] = []
	for target_kind in ["innocent", "demon"]:
		var packed := load("res://scenes/graybox/target_actor.tscn") as PackedScene
		var target := packed.instantiate()
		target.target_kind = target_kind
		Engine.get_main_loop().root.add_child(target)
		await Engine.get_main_loop().process_frame
		var visual := target.get_node("Visual") as AnimatedSprite2D
		var frames_path: String = visual.sprite_frames.resource_path if visual != null and visual.sprite_frames != null else ""
		var expected := "sheep.tres" if target_kind == "innocent" else "imp.tres"
		if not frames_path.ends_with(expected):
			failures.append("%s received %s" % [target_kind, frames_path])
		target.queue_free()
		await Engine.get_main_loop().process_frame
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}


func test_top_down_scene_boundaries_remain_stable() -> Dictionary:
	var packed := load("res://scenes/graybox/top_down_town.tscn") as PackedScene
	var town := packed.instantiate()
	Engine.get_main_loop().root.add_child(town)
	await Engine.get_main_loop().process_frame
	var player := town.get_node("Player") as CharacterBody2D
	var failures: Array[String] = []
	# Contacts follow the 14 x 22 prototype collider (WorldMap body): half-width 7 and height 22.
	# The town walls are still the 32 px layout and move with the step-3 town port.
	for sample in [
		{"position": Vector2(96, 272), "action": "move_left", "axis": "x", "expected": 23.0},
		{"position": Vector2(320, 96), "action": "move_up", "axis": "y", "expected": 38.0},
		{"position": Vector2(320, 280), "action": "move_down", "axis": "y", "expected": 344.0},
		{"position": Vector2(560, 192), "action": "move_right", "axis": "x", "expected": 617.0},
	]:
		player.global_position = sample["position"]
		player.velocity = Vector2.ZERO
		Input.action_press(sample["action"])
		for index in 50:
			await Engine.get_main_loop().physics_frame
		Input.action_release(sample["action"])
		var first: float = player.global_position.x if sample["axis"] == "x" else player.global_position.y
		for index in 8:
			await Engine.get_main_loop().physics_frame
		var settled: float = player.global_position.x if sample["axis"] == "x" else player.global_position.y
		if not is_finite(settled) or absf(settled - float(sample["expected"])) > 0.1:
			failures.append("%s contact settled at %s, expected %s" % [
				sample["axis"],
				settled,
				sample["expected"],
			])
		if absf(settled - first) > 0.1:
			failures.append("%s contact jittered from %s to %s" % [sample["axis"], first, settled])
	town.queue_free()
	await Engine.get_main_loop().process_frame
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}


func test_side_scroll_boundary_and_floor_contact_are_stable() -> Dictionary:
	var packed := load("res://scenes/graybox/side_scroll_arena.tscn") as PackedScene
	var arena := packed.instantiate()
	Engine.get_main_loop().root.add_child(arena)
	await Engine.get_main_loop().process_frame
	arena.get_node("TownGate").monitoring = false
	var player := arena.get_node("Player") as CharacterBody2D
	var failures: Array[String] = []
	player.global_position = Vector2(96, 240)
	for index in 40:
		await Engine.get_main_loop().physics_frame
	if absf(player.global_position.y - 288.0) > 0.1:
		failures.append("floor contact settled at y=%s instead of 288" % player.global_position.y)
	for sample in [
		{"position": Vector2(96, 288), "action": "move_left", "expected": 23.0},
		{"position": Vector2(560, 288), "action": "move_right", "expected": 617.0},
	]:
		player.global_position = sample["position"]
		player.velocity = Vector2.ZERO
		Input.action_press(sample["action"])
		for index in 60:
			await Engine.get_main_loop().physics_frame
		Input.action_release(sample["action"])
		var first := player.global_position.x
		for index in 8:
			await Engine.get_main_loop().physics_frame
		# Wall contact resolves within one frame of travel, so allow one frame of speed (110 / 60 px).
		var contact_tolerance := maxf(0.1, GrayboxConfig.SIDE_SCROLL_SPEED / 60.0)
		if not is_finite(player.global_position.x) or absf(player.global_position.x - sample["expected"]) > contact_tolerance:
			failures.append("%s contact settled at x=%s" % [
				sample["action"],
				player.global_position.x,
			])
		if absf(player.global_position.x - first) > 0.1:
			failures.append("%s contact jittered from %s to %s" % [
				sample["action"],
				first,
				player.global_position.x,
			])
	arena.queue_free()
	await Engine.get_main_loop().process_frame
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}


func test_camera_zoom_rule_is_1x_overworld_and_1_5x_elsewhere() -> Dictionary:
	var failures: Array[String] = []
	for scene_path in [
		"res://scenes/graybox/top_down_player.tscn",
		"res://scenes/graybox/side_scroll_player.tscn",
	]:
		var packed := load(scene_path) as PackedScene
		var instance := packed.instantiate()
		Engine.get_main_loop().root.add_child(instance)
		await Engine.get_main_loop().process_frame
		var cam := instance.get_node("Camera2D") as Camera2D
		if not cam.zoom.is_equal_approx(Vector2(1.5, 1.5)):
			failures.append("%s camera zoom is %s, expected 1.5" % [scene_path, cam.zoom])
		instance.queue_free()
		await Engine.get_main_loop().process_frame
	# The overworld instance overrides the default to 1.0x; checked on the exported value so the
	# overworld hub's own _ready (which needs a live run) does not have to run here.
	var overworld := (load("res://scenes/campaigns/jonah/overworld.tscn") as PackedScene).instantiate()
	var overworld_player := overworld.get_node("Player")
	if float(overworld_player.get("camera_zoom")) != 1.0:
		failures.append("overworld camera_zoom is %s, expected 1.0" % str(overworld_player.get("camera_zoom")))
	overworld.free()
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}


func test_gath_hepher_ground_is_painted_16px_tiles() -> Dictionary:
	var failures: Array[String] = []
	var hub := (load("res://scenes/campaigns/jonah/gath_hepher.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(hub)
	await Engine.get_main_loop().process_frame
	var ground := hub.get_node_or_null("Ground") as TileMapLayer
	if ground == null:
		failures.append("Gath-hepher has no TileMapLayer Ground")
	else:
		if ground.tile_set == null or ground.tile_set.tile_size != Vector2i(16, 16):
			failures.append("Gath-hepher ground TileSet is not 16 px")
		if ground.get_used_cells().size() != 40 * 23:
			failures.append("Gath-hepher ground painted %d cells, expected 920" % ground.get_used_cells().size())
		if ground.collision_enabled:
			failures.append("Gath-hepher ground layer must not add collision")
		# The dirt street runs x 48..592 at y 240..272, so cell (3, 15) is road and (2, 15) is grass.
		if ground.get_cell_source_id(Vector2i(3, 15)) != 0 or ground.get_cell_atlas_coords(Vector2i(3, 15)) != Vector2i(0, 1):
			failures.append("street west end must be the road's left cap at cell (3, 15)")
		if ground.get_cell_atlas_coords(Vector2i(2, 15)) == Vector2i(0, 1):
			failures.append("cell (2, 15) must be grass, not street")
	if hub.has_node("Path"):
		failures.append("the 32 px-era ColorRect Path must be gone; the street is painted into Ground")
	hub.queue_free()
	await Engine.get_main_loop().process_frame
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}


func test_player_animations_match_movement_state() -> Dictionary:
	var failures: Array[String] = []
	var top_down_packed := load("res://scenes/graybox/top_down_player.tscn") as PackedScene
	var top_down := top_down_packed.instantiate()
	Engine.get_main_loop().root.add_child(top_down)
	await Engine.get_main_loop().process_frame
	var td_visual := top_down.get_node("Visual") as AnimatedSprite2D
	if td_visual.animation != &"idle_down":
		failures.append("top_down idle animation was %s" % td_visual.animation)
	top_down.face(Vector2.RIGHT)
	if td_visual.animation != &"idle_right" or td_visual.flip_h:
		failures.append("top_down face right gave %s flip_h=%s" % [td_visual.animation, td_visual.flip_h])
	top_down.face(Vector2.LEFT)
	if td_visual.animation != &"idle_right" or not td_visual.flip_h:
		failures.append("top_down face left gave %s flip_h=%s" % [td_visual.animation, td_visual.flip_h])
	top_down.queue_free()
	await Engine.get_main_loop().process_frame

	var side_packed := load("res://scenes/graybox/side_scroll_player.tscn") as PackedScene
	var side := side_packed.instantiate()
	Engine.get_main_loop().root.add_child(side)
	await Engine.get_main_loop().process_frame
	var ss_visual := side.get_node("Visual") as AnimatedSprite2D
	if ss_visual.animation != &"fall":
		failures.append("side_scroll airborne animation was %s" % ss_visual.animation)
	side.queue_free()
	await Engine.get_main_loop().process_frame
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}
