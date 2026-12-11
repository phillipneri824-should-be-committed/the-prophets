extends RefCounted

## Gath-hepher village layout (spec-gath-hepher-village-layout). One test per acceptance criterion.

const TENT_TEXTURE := "res://art/props/tent.png"
## The walking lane (street rows y 240..272), spanning the full village width.
const LANE := Rect2(0, 240, 960, 32)
const SIM_STEP := 1.0 / 60.0
const SIM_STEPS := 600


func test_village_has_no_tents() -> Dictionary:
	RunState.clear_unsafe_states()
	Engine.get_main_loop().paused = false
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var has_tent_nodes := hub.has_node("BuildingNorth") or hub.has_node("BuildingEast")
	var tent_sprites := _tent_sprite_paths(hub)
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	return _expect(
		not has_tent_nodes and tent_sprites.is_empty(),
		"village must have no tent props (nodes=%s sprites=%s)" % [has_tent_nodes, tent_sprites],
	)


func test_village_has_ten_houses_and_two_shops() -> Dictionary:
	RunState.clear_unsafe_states()
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var houses := _group_in(hub, "village_house")
	var shops := _group_in(hub, "village_shop")
	var jonahs := _group_in(hub, "jonahs_house")
	# Compare against the house list before cleanup frees these nodes.
	var jonahs_is_house := jonahs.size() == 1 and houses.has(jonahs[0])
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	return _expect(
		houses.size() == 10 and shops.size() == 2 and jonahs_is_house,
		"expected 10 houses (1 Jonah's), 2 shops (houses=%d shops=%d jonahs=%d)"
		% [houses.size(), shops.size(), jonahs.size()],
	)


func test_village_bounds_match_ground_and_camera() -> Dictionary:
	RunState.clear_unsafe_states()
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var ground: Node = hub.get_node("Ground")
	var columns := int(ground.get("columns"))
	var rows := int(ground.get("rows"))
	var y_sorted := bool((hub as Node2D).y_sort_enabled)
	var camera := hub.get_node("Player/Camera2D") as Camera2D
	# Capture before cleanup: the hub is freed at the end of the frame.
	var limit_right := camera.limit_right
	var limit_bottom := camera.limit_bottom
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	var ok := y_sorted and columns * 16 == 960 and rows * 16 == 544 and limit_right == 960 and limit_bottom == 544
	return _expect(
		ok,
		"y_sort=%s ground %dx%d cells and camera limits (%d, %d) must match 960 x 544"
		% [y_sorted, columns, rows, limit_right, limit_bottom],
	)


func test_village_anchors_unchanged() -> Dictionary:
	# Authored positions, read from the packed scene before any runtime code can move actors.
	var hub := (load(GrayboxConfig.GATH_HEPHER_SCENE) as PackedScene).instantiate()
	var expected := {
		"Player": Vector2(256, 272),
		"JoppaGate": Vector2(48, 256),
		"CallMarker": Vector2(400, 240),
		"Neighbor": Vector2(320, 256),
		"StuckSheep": Vector2(168, 316),
	}
	var mismatches: Array[String] = []
	for node_name in expected:
		var node := hub.get_node_or_null(node_name) as Node2D
		if node == null:
			mismatches.append("%s=missing" % node_name)
		elif node.position != expected[node_name]:
			mismatches.append("%s=%s" % [node_name, node.position])
	hub.free()
	return _expect(mismatches.is_empty(), "anchors moved: %s" % [mismatches])


func test_village_buildings_stay_off_the_lane() -> Dictionary:
	RunState.clear_unsafe_states()
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var problems: Array[String] = []
	for group in ["village_house", "village_shop"]:
		for building in _group_in(hub, group):
			var body := building as Node2D
			var collision := body.get_node_or_null("Collision") as CollisionShape2D
			var shape: RectangleShape2D = null
			if collision != null:
				shape = collision.shape as RectangleShape2D
			if shape == null:
				problems.append("%s has no rectangle collision" % body.name)
				continue
			# Read the real collider, not a constant: centre and size from the shape itself.
			var footprint := Rect2(collision.global_position - shape.size * 0.5, shape.size)
			if footprint.intersects(LANE):
				problems.append(str(body.name))
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	return _expect(problems.is_empty(), "buildings overlap the lane or lack colliders: %s" % [problems])


func test_village_free_sheep_roam_only_pasture() -> Dictionary:
	RunState.clear_unsafe_states()
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var sheep := _group_in(hub, "village_sheep")
	var problems: Array[String] = []
	if sheep.size() < 4 or sheep.size() > 6:
		problems.append("count %d not in 4..6" % sheep.size())
	for animal in sheep:
		var node := animal as Node2D
		var pasture: Rect2 = node.get("pasture")
		var start := node.position
		if node.get_node_or_null("Status") != null:
			problems.append("%s has a status label" % node.name)
		if not (node is CharacterBody2D) or node.get_node_or_null("CollisionShape2D") == null:
			problems.append("%s lacks solid collision" % node.name)
		if LANE.intersects(pasture):
			problems.append("%s pasture overlaps the lane" % node.name)
		# Drive the wander for simulated seconds and check it never leaves the pasture.
		var escaped := false
		for _step in SIM_STEPS:
			node.call("_step_wander", SIM_STEP)
			if not pasture.grow(0.5).has_point(node.position):
				escaped = true
				break
		if escaped:
			problems.append("%s left its pasture" % node.name)
		if node.position.distance_to(start) < 1.0:
			problems.append("%s never moved" % node.name)
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	return _expect(problems.is_empty(), "free sheep rules broken: %s" % [problems])


func test_village_villagers_are_inert() -> Dictionary:
	RunState.clear_unsafe_states()
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var villagers := _group_in(hub, "village_villager")
	var problems: Array[String] = []
	# Count is 10 per spec-village-npc-routines (supersedes the layout spec's 4..5 bound).
	if villagers.size() != 10:
		problems.append("count %d is not 10" % villagers.size())
	for villager in villagers:
		# interact() is allowed since spec-village-greetings; it is gated there (see test_gath_hepher_greetings).
		if villager.get_node_or_null("Status") != null:
			problems.append("%s has a nameplate" % villager.name)
		var prompt := villager.get_node_or_null("Prompt") as Label
		var speech := villager.get_node_or_null("Speech") as Label
		if prompt == null or speech == null or prompt.visible or speech.visible:
			problems.append("%s greeting labels missing or visible at start" % villager.name)
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	return _expect(problems.is_empty(), "villager rules broken: %s" % [problems])


func _spawn_hub() -> Node:
	var scene := load(GrayboxConfig.GATH_HEPHER_SCENE) as PackedScene
	var hub := scene.instantiate()
	Engine.get_main_loop().root.add_child(hub)
	return hub


func _cleanup(hub: Node) -> void:
	if hub.has_node("StorySceneRunner"):
		var runner: Node = hub.get_node("StorySceneRunner")
		if bool(runner.is_active()):
			runner.abort()
	hub.queue_free()
	# The hub writes durable site state on entry; leave run state clean for later suites.
	RunState.reset_new_run()


## Nodes of a group that belong to this hub instance only (the tree may hold other scenes).
func _group_in(hub: Node, group: String) -> Array:
	var tree: SceneTree = Engine.get_main_loop()
	var found: Array = []
	for node in tree.get_nodes_in_group(group):
		if hub.is_ancestor_of(node):
			found.append(node)
	return found


func _tent_sprite_paths(root: Node) -> Array[String]:
	var found: Array[String] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Sprite2D:
			var texture := (node as Sprite2D).texture
			if texture != null and texture.resource_path == TENT_TEXTURE:
				found.append(str(node.get_path()))
		for child in node.get_children():
			stack.append(child)
	return found


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message if not condition else ""}
