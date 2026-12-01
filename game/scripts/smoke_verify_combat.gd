extends SceneTree

## Headless smoke: light attack hits demon (defeat) and innocent (react, still present).
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_combat.gd


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	if not InputMap.has_action(&"attack"):
		push_error("smoke_verify_combat: InputMap missing action attack")
		quit(1)
		return

	var packed := load("res://scenes/sample_space.tscn") as PackedScene
	if packed == null:
		push_error("smoke_verify_combat: failed to load sample_space.tscn")
		quit(1)
		return

	var root := packed.instantiate()
	get_root().add_child(root)
	await process_frame
	await process_frame

	var player := root.get_node_or_null("Player") as CharacterBody2D
	var demon := root.get_node_or_null("World/Demon") as Area2D
	var innocent := root.get_node_or_null("World/Innocent") as Area2D
	var fail_pit := root.get_node_or_null("World/FailPit") as Area2D
	var checkpoint := root.get_node_or_null("World/CheckpointMid") as Area2D
	if player == null or demon == null or innocent == null:
		push_error("smoke_verify_combat: missing Player, Demon, or Innocent")
		quit(1)
		return
	if fail_pit == null or checkpoint == null:
		push_error("smoke_verify_combat: FailPit / CheckpointMid must remain")
		quit(1)
		return

	if not demon.has_method("receive_hit"):
		push_error("smoke_verify_combat: Demon missing receive_hit")
		quit(1)
		return
	if not innocent.has_method("react_to_hit"):
		push_error("smoke_verify_combat: Innocent missing react_to_hit")
		quit(1)
		return

	# Visual-read proxy: distinct non-human vs animal labels (no tutorial lecture).
	var demon_sign := demon.get_node_or_null("Sign") as Label
	var innocent_sign := innocent.get_node_or_null("Sign") as Label
	if demon_sign == null or demon_sign.text != "DEMON":
		push_error("smoke_verify_combat: Demon must show DEMON label for non-human read")
		quit(1)
		return
	if innocent_sign == null or innocent_sign.text != "SHEEP":
		push_error("smoke_verify_combat: Innocent must show SHEEP label")
		quit(1)
		return
	if demon.get_node_or_null("HornL") == null or demon.get_node_or_null("Glow") == null:
		push_error("smoke_verify_combat: Demon missing supernatural silhouette parts")
		quit(1)
		return

	# Pause during attack: try_attack ignored while tree paused; resume safe.
	player.global_position = Vector2(610, 500)
	player.velocity = Vector2.ZERO
	paused = true
	var started_while_paused: bool = bool(player.call("try_attack"))
	paused = false
	await physics_frame
	if started_while_paused:
		push_error("smoke_verify_combat: try_attack must refuse while paused")
		quit(1)
		return
	if not is_instance_valid(demon) or demon.get_parent() == null:
		push_error("smoke_verify_combat: attack while paused must not defeat demon")
		quit(1)
		return

	# Face right toward Platform B targets and walk near the demon.
	player.global_position = Vector2(610, 500)
	player.velocity = Vector2.ZERO
	Input.action_press("move_right")
	for _i in 8:
		await physics_frame
	Input.action_release("move_right")
	await physics_frame

	Input.action_press("attack")
	await physics_frame
	Input.action_release("attack")
	# Attack window + defeat tween.
	for _i in 36:
		await physics_frame

	if is_instance_valid(demon) and demon.get_parent() != null:
		push_error("smoke_verify_combat: demon should be defeated/banished after hit")
		quit(1)
		return

	if not is_instance_valid(innocent) or innocent.get_parent() == null:
		push_error("smoke_verify_combat: innocent must still be present after combat")
		quit(1)
		return

	# Hit the innocent with the same attack verb.
	player.global_position = Vector2(750, 500)
	player.velocity = Vector2.ZERO
	Input.action_press("move_right")
	for _i in 6:
		await physics_frame
	Input.action_release("move_right")
	await physics_frame

	var annoyance_before: int = int(innocent.call("get_annoyance"))
	Input.action_press("attack")
	await physics_frame
	Input.action_release("attack")
	for _i in 24:
		await physics_frame

	if not is_instance_valid(innocent) or innocent.get_parent() == null:
		push_error("smoke_verify_combat: innocent must not be removed by attack")
		quit(1)
		return
	var annoyance_after: int = int(innocent.call("get_annoyance"))
	if annoyance_after <= annoyance_before:
		push_error("smoke_verify_combat: innocent should react_to_hit (annoyance hook)")
		quit(1)
		return

	# Soft-fail during an active swing must cancel the hitbox (no post-respawn hits).
	var save := get_root().get_node_or_null("SaveGame")
	if save == null:
		push_error("smoke_verify_combat: SaveGame missing")
		quit(1)
		return
	var demon_scene := load("res://scenes/demon.tscn") as PackedScene
	var world := root.get_node("World")
	var mid_demon := demon_scene.instantiate() as Area2D
	mid_demon.name = "DemonSoftFail"
	world.add_child(mid_demon)
	# At checkpoint: only reachable by a live hitbox that teleports with the player.
	mid_demon.global_position = Vector2(700, 510)
	save.call("set_checkpoint", "combat_cp", Vector2(720, 510))
	# Start swing far from the demon so the only risk is post-respawn overlap.
	player.global_position = Vector2(980, 500)
	player.velocity = Vector2.ZERO
	player.set("_facing", -1.0)
	if not bool(player.call("try_attack")):
		push_error("smoke_verify_combat: expected attack to start before soft-fail")
		quit(1)
		return
	await physics_frame
	if not is_instance_valid(mid_demon) or mid_demon.get_parent() == null:
		push_error("smoke_verify_combat: pre-respawn swing must not reach checkpoint demon")
		quit(1)
		return
	player.call("soft_fail_respawn")
	await physics_frame
	var hitbox := player.get_node_or_null("AttackHitbox") as Area2D
	var hit_shape := player.get_node_or_null("AttackHitbox/CollisionShape2D") as CollisionShape2D
	if hitbox == null or hitbox.monitoring or (hit_shape != null and not hit_shape.disabled):
		push_error("smoke_verify_combat: soft-fail must cancel attack hitbox")
		quit(1)
		return
	if bool(player.get("_attacking")):
		push_error("smoke_verify_combat: soft-fail must clear _attacking")
		quit(1)
		return
	for _i in 20:
		await physics_frame
	if not is_instance_valid(mid_demon) or mid_demon.get_parent() == null:
		push_error("smoke_verify_combat: cancelled swing must not defeat demon at checkpoint")
		quit(1)
		return

	player.global_position = Vector2(900, 720)
	player.velocity = Vector2.ZERO
	for _i in 8:
		await physics_frame
	var cp_pos: Vector2 = save.call("get_checkpoint_position")
	if player.global_position.distance_to(cp_pos) > 16.0:
		push_error(
			"smoke_verify_combat: soft-fail respawn broken after combat (got %s)"
			% player.global_position
		)
		quit(1)
		return

	print("smoke_verify_combat: OK (demon defeat + innocent react + soft-fail intact)")
	quit(0)
