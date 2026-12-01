extends SceneTree

## Headless smoke for story 1 matrix rows (launch + traversable sample space).
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify.gd


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for action_name in [&"move_left", &"move_right", &"jump"]:
		if not InputMap.has_action(action_name):
			push_error("smoke_verify: InputMap missing action %s" % String(action_name))
			quit(1)
			return

	var packed := load("res://scenes/sample_space.tscn") as PackedScene
	if packed == null:
		push_error("smoke_verify: failed to load sample_space.tscn")
		quit(1)
		return

	var root := packed.instantiate()
	get_root().add_child(root)
	await process_frame
	await process_frame

	var player := root.get_node_or_null("Player") as CharacterBody2D
	var start := root.get_node_or_null("World/StartLandmark")
	var end := root.get_node_or_null("World/EndLandmark")
	if player == null or start == null or end == null:
		push_error("smoke_verify: missing Player, StartLandmark, or EndLandmark")
		quit(1)
		return

	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		push_error("smoke_verify: Player missing Camera2D (H/V follow)")
		quit(1)
		return

	if end.global_position.x <= start.global_position.x:
		push_error("smoke_verify: END should be to the right of START")
		quit(1)
		return
	if end.global_position.y >= start.global_position.y:
		push_error("smoke_verify: END should be above START (vertical travel)")
		quit(1)
		return

	var ground := root.get_node_or_null("World/GroundStart")
	var fail_pit := root.get_node_or_null("World/FailPit") as Area2D
	if ground == null or fail_pit == null:
		push_error("smoke_verify: need GroundStart pad and FailPit gap")
		quit(1)
		return

	var start_x := player.global_position.x
	Input.action_press("move_right")
	for _i in 12:
		await physics_frame
	Input.action_release("move_right")

	if player.global_position.x <= start_x + 4.0:
		push_error("smoke_verify: player did not move right via movement controls")
		quit(1)
		return
	if fail_pit.overlaps_body(player):
		push_error("smoke_verify: short walk on start pad should not hit kill pit")
		quit(1)
		return

	print("smoke_verify: OK (launch scene + traverse setup + H/V landmarks)")
	quit(0)
