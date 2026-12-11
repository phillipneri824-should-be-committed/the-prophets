extends RefCounted

## Gath-hepher villager routines (spec-village-npc-routines). One test per acceptance criterion.

const VILLAGER := preload("res://scripts/campaigns/jonah/village_villager.gd")
const SIM_STEP := 1.0 / 60.0
const SIM_STEPS := 3600
const CELL := 16.0
const WEST_STREET_CELL_LIMIT := 20  # street cells x < 20 are the gate approach (x < 320 px)
const STREET_ROWS := [15, 16]
const CROWD_RADIUS := 80.0
const STREET_POINT := Vector2(328, 248)  # street cell (20, 15), just east of the gate approach
const SHOP_DOOR_01 := Vector2(184, 120)  # Shop01 door cell (11, 7)


func test_stops_are_path_cells_reachable_from_the_street_and_homes_avoid_jonahs_house() -> Dictionary:
	RunState.clear_unsafe_states()
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var ground: Node = hub.get_node("Ground")
	var problems: Array[String] = []
	var villagers := _group_in(hub, "village_villager")
	if villagers.size() != 10:
		problems.append("count %d is not 10" % villagers.size())
	var routes = null
	for villager in villagers:
		var node := villager as Node2D
		var stops: Array = node.get("_stops")
		if stops.is_empty():
			problems.append("%s has no routine" % node.name)
			continue
		routes = node.get("_routes")
		var home := node.get_node_or_null(node.get("home")) as Node2D
		if home == null or home.is_in_group("jonahs_house"):
			problems.append("%s home is missing or Jonah's house" % node.name)
		for stop in stops:
			var point: Vector2 = stop
			if not bool(ground.call("is_path_cell", _cell_of(point))):
				problems.append("%s stop %s is off the path" % [node.name, point])
			if _cell_of(point).x < WEST_STREET_CELL_LIMIT and STREET_ROWS.has(_cell_of(point).y):
				problems.append("%s stop %s is in the gate approach" % [node.name, point])
			if routes != null and routes.route(STREET_POINT, point).is_empty():
				problems.append("%s stop %s is not reachable from the street" % [node.name, point])
	if routes != null:
		for building in _group_in(hub, "village_house") + _group_in(hub, "village_shop"):
			var body := building as Node2D
			var door: Vector2i = routes.door_cell_of(body)
			if body.is_in_group("jonahs_house"):
				if door != routes.NO_CELL:
					problems.append("Jonah's house has a villager door")
			elif door == routes.NO_CELL:
				problems.append("%s has no door cell" % body.name)
			elif routes.route(STREET_POINT, routes.center_of(door)).is_empty():
				problems.append("%s door is not reachable from the street" % body.name)
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	return _expect(problems.is_empty(), "routine stops broken: %s" % [problems])


func test_every_villager_visits_a_shop_door() -> Dictionary:
	RunState.clear_unsafe_states()
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var villagers := _group_in(hub, "village_villager")
	var without_shop: Array[String] = []
	for villager in villagers:
		var node := villager as Node2D
		var routes = node.get("_routes")
		var stops: Array = node.get("_stops")
		var visits_shop := false
		for stop in stops:
			var building: Node2D = routes.building_at(routes.cell_of(stop)) if routes != null else null
			if building != null and building.is_in_group("village_shop"):
				visits_shop = true
		if not visits_shop:
			without_shop.append(str(node.name))
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	return _expect(without_shop.is_empty(), "villagers without a shop door: %s" % [without_shop])


func test_villagers_walk_only_path_cells_and_never_pause_in_gate_approach() -> Dictionary:
	RunState.clear_unsafe_states()
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var ground: Node = hub.get_node("Ground")
	var villagers := _group_in(hub, "village_villager")
	var problems: Array[String] = []
	var moved := {}
	for _step in SIM_STEPS:
		for villager in villagers:
			var node := villager as Node2D
			var before := node.global_position
			villager.call("_physics_process", SIM_STEP)
			if node.global_position != before:
				moved[node] = true
			if not node.visible:
				continue
			var cell := _cell_of(node.global_position)
			if not bool(ground.call("is_path_cell", cell)):
				problems.append("%s on non-path cell %s" % [node.name, cell])
			if node.get("_state") == VILLAGER.State.PAUSE and cell.x < WEST_STREET_CELL_LIMIT and STREET_ROWS.has(cell.y):
				problems.append("%s paused in the gate approach at %s" % [node.name, cell])
		if problems.size() > 5:
			break
	if moved.size() != villagers.size():
		problems.append("only %d of %d villagers ever moved" % [moved.size(), villagers.size()])
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	return _expect(problems.is_empty(), "walking rules broken: %s" % [problems.slice(0, 5)])


func test_second_villager_waits_for_a_reserved_door_then_gets_in() -> Dictionary:
	RunState.clear_unsafe_states()
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var villager := hub.get_node("VillagerMarket") as Node2D
	var routes = villager.get("_routes")
	var door: Vector2i = routes.cell_of(SHOP_DOOR_01)
	var holder := Node.new()
	routes.try_reserve(door, holder)
	var waited := false
	for _step in 1200:
		villager.call("_physics_process", SIM_STEP)
		if villager.get("_state") == VILLAGER.State.DOOR_WAIT:
			waited = true
			break
	# While the door is held, the villager must still be outside.
	var outside_while_waiting := villager.visible
	routes.release(door, holder)
	var entered := false
	for _step in 1200:
		villager.call("_physics_process", SIM_STEP)
		if not villager.visible:
			entered = true
			break
	holder.free()
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	return _expect(
		waited and outside_while_waiting and entered,
		"door wait: waited=%s outside=%s entered_after_release=%s" % [waited, outside_while_waiting, entered],
	)


func test_player_in_the_way_is_yielded_to_then_the_villager_takes_a_new_leg() -> Dictionary:
	RunState.clear_unsafe_states()
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var villager := hub.get_node("VillagerMarket") as Node2D
	var player := hub.get_node("Player") as Node2D
	# Stand the player on the villager's first stop, the Shop01 door, and hold still.
	player.global_position = SHOP_DOOR_01
	var overlapped := false
	var changed_leg := false
	for _step in 600:
		villager.call("_physics_process", SIM_STEP)
		if _bodies_overlap(villager, player):
			overlapped = true
		if int(villager.get("_stop")) != 0:
			changed_leg = true
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	return _expect(
		not overlapped and changed_leg,
		"player contact: overlapped=%s picked_new_leg=%s" % [overlapped, changed_leg],
	)


func test_visits_hide_the_villager_and_remove_its_collider() -> Dictionary:
	RunState.clear_unsafe_states()
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var villagers := _group_in(hub, "village_villager")
	var problems: Array[String] = []
	var visits_seen := 0
	var was_inside := {}
	for _step in SIM_STEPS:
		for villager in villagers:
			villager.call("_physics_process", SIM_STEP)
			var node := villager as Node2D
			if not node.visible:
				if node.collision_layer != 0:
					problems.append("%s hidden but still collidable" % node.name)
				if not was_inside.get(node, false):
					visits_seen += 1
				was_inside[node] = true
			else:
				was_inside[node] = false
	if visits_seen == 0:
		problems.append("no visit happened in %d steps" % SIM_STEPS)
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	return _expect(problems.is_empty(), "visit rules broken (visits=%d): %s" % [visits_seen, problems.slice(0, 5)])


func test_dialogue_freezes_every_villager() -> Dictionary:
	RunState.clear_unsafe_states()
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var villagers := _group_in(hub, "village_villager")
	var before := {}
	for villager in villagers:
		before[villager] = (villager as Node2D).global_position
	RunState.transient["dialogue_active"] = true
	for _step in 120:
		for villager in villagers:
			villager.call("_physics_process", SIM_STEP)
	RunState.transient["dialogue_active"] = false
	var moved: Array[String] = []
	for villager in villagers:
		if (villager as Node2D).global_position != before[villager]:
			moved.append(str((villager as Node2D).name))
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	return _expect(moved.is_empty(), "villagers moved during dialogue: %s" % [moved])


func test_no_villager_has_more_than_two_outdoor_neighbours_within_80_px() -> Dictionary:
	RunState.clear_unsafe_states()
	var hub := _spawn_hub()
	await Engine.get_main_loop().process_frame
	var villagers := _group_in(hub, "village_villager")
	var worst := 0
	var detail := ""
	for step in SIM_STEPS:
		for villager in villagers:
			villager.call("_physics_process", SIM_STEP)
		for villager in villagers:
			var node := villager as Node2D
			if not node.visible:
				continue
			var near := 0
			var names: Array[String] = []
			for other in villagers:
				var neighbour := other as Node2D
				if neighbour == node or not neighbour.visible:
					continue
				if neighbour.global_position.distance_to(node.global_position) <= CROWD_RADIUS:
					near += 1
					names.append("%s@%s" % [neighbour.name, neighbour.global_position])
			if near > worst:
				worst = near
				detail = "step %d: %s@%s near %s" % [step, node.name, node.global_position, names]
	_cleanup(hub)
	await Engine.get_main_loop().process_frame
	return _expect(worst <= 2, "a villager had %d outdoor neighbours within 80 px (limit 2): %s" % [worst, detail])


## True when the villager's body rectangle overlaps the player's collision rectangle.
func _bodies_overlap(villager: Node2D, player: Node2D) -> bool:
	var mine := Rect2(villager.global_position + VILLAGER.BODY_CENTER - VILLAGER.BODY_SIZE * 0.5, VILLAGER.BODY_SIZE)
	var shape_node := player.get_node("CollisionShape2D") as CollisionShape2D
	var rect := shape_node.shape as RectangleShape2D
	var theirs := Rect2(shape_node.global_position - rect.size * 0.5, rect.size)
	return mine.intersects(theirs)


func _cell_of(point: Vector2) -> Vector2i:
	return Vector2i((point / CELL).floor())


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
	RunState.transient["dialogue_active"] = false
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


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message if not condition else ""}
