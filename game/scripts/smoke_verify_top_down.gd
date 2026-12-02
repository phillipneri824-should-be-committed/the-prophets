extends SceneTree

## Headless smoke: overworld + both towns walk a top-down plane in eight directions;
## town poke targets are reachable on foot; adventure stub keeps side-scroller gravity.
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_top_down.gd

const PLANE_SCENES := [
	"res://scenes/overworld.tscn",
	"res://scenes/town_joppa.tscn",
	"res://scenes/town_jerusalem.tscn",
]
const TOWN_POKE_TARGETS := [
	"World/HarborFriend",
	"World/Campfire/InteractZone",
	"World/SupplyCrate/InteractZone",
	"World/OverworldExit",
]
const MOVE_ACTIONS := [&"move_left", &"move_right", &"move_up", &"move_down"]


func _initialize() -> void:
	call_deferred("_run")


func _run():
	await process_frame
	var save := get_root().get_node_or_null("SaveGame")
	if save == null:
		return _fail("SaveGame autoload missing")
	_clear_autosave(save)

	for action in MOVE_ACTIONS:
		if not InputMap.has_action(action):
			return _fail("missing input action %s" % action)

	for path in PLANE_SCENES:
		if not await _smoke_plane(path):
			return
	for path in ["res://scenes/town_joppa.tscn", "res://scenes/town_jerusalem.tscn"]:
		if not await _smoke_town_reachable(path):
			return
	if not await _smoke_adventure_side_scroll():
		return

	_clear_autosave(save)
	print("smoke_verify_top_down: OK (8-dir plane on overworld + towns, poke reachable, adventure side-scroll)")
	quit(0)


func _mount(path: String) -> CharacterBody2D:
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	if change_scene_to_file(path) != OK:
		return null
	await process_frame
	await process_frame
	await physics_frame
	return current_scene.get_node_or_null("Player") as CharacterBody2D if current_scene else null


func _smoke_plane(path: String) -> bool:
	var player := await _mount(path)
	if player == null:
		return _fail("%s: missing Player" % path)
	if not bool(player.get("top_down")):
		return _fail("%s: Player should be top_down" % path)
	if bool(player.get("allow_plane_jump")):
		return _fail("%s: plane jump should stay stubbed off until decided" % path)

	# Idle: no gravity drift on the plane.
	player.velocity = Vector2.ZERO
	var idle_start := player.global_position
	await _frames(12)
	if player.global_position.distance_to(idle_start) > 1.0:
		return _fail("%s: player drifted while idle (gravity on plane?)" % path)

	# Up (W): moves north, not sideways.
	var d_up := await _walk([&"move_up"], 12, player)
	if d_up.y > -20.0 or absf(d_up.x) > 2.0:
		return _fail("%s: move_up should walk north (delta=%s)" % [path, d_up])

	# Down (S).
	var d_down := await _walk([&"move_down"], 12, player)
	if d_down.y < 20.0 or absf(d_down.x) > 2.0:
		return _fail("%s: move_down should walk south (delta=%s)" % [path, d_down])

	# Diagonal: both axes move; speed is normalized to the cardinal speed.
	var d_right := await _walk([&"move_right"], 12, player)
	var d_diag := await _walk([&"move_right", &"move_down"], 12, player)
	if d_diag.x < 10.0 or d_diag.y < 10.0:
		return _fail("%s: diagonal should move on both axes (delta=%s)" % [path, d_diag])
	if absf(d_diag.length() - d_right.length()) > 4.0:
		return _fail(
			"%s: diagonal speed should match cardinal (diag=%s right=%s)"
			% [path, d_diag.length(), d_right.length()]
		)
	var d_diag2 := await _walk([&"move_left", &"move_up"], 12, player)
	if d_diag2.x > -10.0 or d_diag2.y > -10.0:
		return _fail("%s: up-left diagonal should move both axes (delta=%s)" % [path, d_diag2])

	# Jump is stubbed off on the plane: no vertical launch.
	var before_jump := player.global_position
	Input.action_press(&"jump")
	await _frames(1)
	Input.action_release(&"jump")
	await _frames(10)
	if player.global_position.distance_to(before_jump) > 1.0:
		return _fail("%s: jump should not move the player on the plane" % path)
	return true


func _smoke_town_reachable(path: String) -> bool:
	var player := await _mount(path)
	if player == null:
		return _fail("%s: missing Player" % path)
	for target_path in TOWN_POKE_TARGETS:
		var target := current_scene.get_node_or_null(target_path) as Node2D
		if target == null:
			return _fail("%s: missing %s" % [path, target_path])
		# Stop short of portals so walking there does not travel mid-test.
		var stop := 90.0 if target_path.ends_with("Exit") else 60.0
		if not await _walk_to(player, target.global_position, stop):
			return _fail(
				"%s: could not walk to %s (stuck at %s)"
				% [path, target_path, player.global_position]
			)
		if current_scene == null or current_scene.scene_file_path != path:
			return _fail("%s: unexpected travel while walking to %s" % [path, target_path])
	return true


func _smoke_adventure_side_scroll() -> bool:
	var player := await _mount("res://scenes/adventure_stub.tscn")
	if player == null:
		return _fail("adventure_stub: missing Player")
	if bool(player.get("top_down")):
		return _fail("adventure_stub: should stay side-scroller (top_down false)")
	await _frames(20)
	player.global_position += Vector2(0, -60)
	player.velocity = Vector2.ZERO
	var lifted_y := player.global_position.y
	await _frames(15)
	if player.global_position.y <= lifted_y + 4.0:
		return _fail("adventure_stub: gravity should pull the player down")
	return true


func _walk(actions: Array, frames: int, player: CharacterBody2D) -> Vector2:
	player.velocity = Vector2.ZERO
	var start := player.global_position
	for a in actions:
		Input.action_press(a)
	await _frames(frames)
	for a in actions:
		Input.action_release(a)
	await _frames(4)
	player.velocity = Vector2.ZERO
	return player.global_position - start


## Steer with WASD actions toward target; true when within stop distance.
func _walk_to(player: CharacterBody2D, target: Vector2, stop: float) -> bool:
	var ok := false
	for _i in 600:
		var delta := target - player.global_position
		if delta.length() <= stop:
			ok = true
			break
		_release_moves()
		if delta.x > 6.0:
			Input.action_press(&"move_right")
		elif delta.x < -6.0:
			Input.action_press(&"move_left")
		if delta.y > 6.0:
			Input.action_press(&"move_down")
		elif delta.y < -6.0:
			Input.action_press(&"move_up")
		await physics_frame
	_release_moves()
	await _frames(2)
	player.velocity = Vector2.ZERO
	return ok


func _release_moves() -> void:
	for a in MOVE_ACTIONS:
		Input.action_release(a)


func _frames(n: int) -> void:
	for _i in n:
		await physics_frame


func _fail(msg: String) -> bool:
	_release_moves()
	push_error("smoke_verify_top_down: %s" % msg)
	quit(1)
	return false


func _clear_autosave(save: Node) -> void:
	var autosave_path: String = save.get("AUTOSAVE_PATH")
	if FileAccess.file_exists(autosave_path):
		DirAccess.remove_absolute(autosave_path)
