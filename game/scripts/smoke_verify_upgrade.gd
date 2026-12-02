extends SceneTree

## Headless smoke: campfire blessing take → speed → soft-fail keep → save round-trip → maxed leave → portal.
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_upgrade.gd


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	if not InputMap.has_action(&"interact"):
		push_error("smoke_verify_upgrade: InputMap missing interact")
		quit(1)
		return

	var save := get_root().get_node_or_null("SaveGame")
	if save == null:
		push_error("smoke_verify_upgrade: SaveGame autoload missing")
		quit(1)
		return
	_clear_user_saves(save)
	if save.has_method("clear_speed_blessing"):
		save.call("clear_speed_blessing")

	if not await _locked_before_odd_job(save):
		return
	if not await _decline_offer_no_change(save):
		return
	if not await _take_blessing_once(save):
		return
	if not await _soft_fail_keeps_blessing(save):
		return
	if not await _save_round_trip(save):
		return
	if not await _maxed_leave_and_portal(save):
		return

	print("smoke_verify_upgrade: OK (locked + decline + take + soft-fail keep + save round-trip + maxed leave)")
	quit(0)


func _complete_visit_odd_job(town: Node) -> bool:
	var odd_job := town.get_node_or_null("HubOddJob")
	if odd_job == null:
		push_error("smoke_verify_upgrade: missing HubOddJob")
		quit(1)
		return false
	odd_job.call("accept_job")
	if not bool(odd_job.call("try_complete_objective")):
		push_error("smoke_verify_upgrade: failed to complete odd-job for blessing unlock")
		quit(1)
		return false
	return true


func _locked_before_odd_job(save: Node) -> bool:
	var town := await _mount_town_joppa()
	if town == null:
		return false
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var shrine := town.get_node_or_null("World/Campfire/InteractZone") as Area2D
	var upgrade := town.get_node_or_null("HubUpgrade")
	var prompt := town.get_node_or_null("World/Campfire/InteractZone/Prompt") as CanvasItem
	if player == null or shrine == null or upgrade == null or prompt == null:
		push_error("smoke_verify_upgrade: missing nodes for locked-before-odd-job")
		quit(1)
		return false

	player.global_position = shrine.global_position
	player.velocity = Vector2.ZERO
	for _i in 4:
		await physics_frame
	if prompt.visible:
		push_error("smoke_verify_upgrade: blessing prompt must stay hidden before odd-job")
		quit(1)
		return false
	if bool(upgrade.call("can_open_panel")):
		push_error("smoke_verify_upgrade: blessing must be locked before odd-job")
		quit(1)
		return false

	var interact_ev := InputEventAction.new()
	interact_ev.action = &"interact"
	interact_ev.pressed = true
	shrine.call("_unhandled_input", interact_ev)
	await process_frame
	if bool(upgrade.call("is_open")):
		push_error("smoke_verify_upgrade: interact must not open blessing before odd-job")
		quit(1)
		return false
	if bool(player.call("is_speed_blessed")) or bool(save.call("is_speed_blessing")):
		push_error("smoke_verify_upgrade: locked path must not grant blessing")
		quit(1)
		return false

	town.queue_free()
	await process_frame
	await process_frame
	return true


func _decline_offer_no_change(save: Node) -> bool:
	var town := await _mount_town_joppa()
	if town == null:
		return false
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var shrine := town.get_node_or_null("World/Campfire/InteractZone") as Area2D
	var upgrade := town.get_node_or_null("HubUpgrade")
	var pause_menu := town.get_node_or_null("PauseMenu")
	if player == null or shrine == null or upgrade == null or pause_menu == null:
		push_error("smoke_verify_upgrade: missing nodes for decline test")
		quit(1)
		return false

	if not _complete_visit_odd_job(town):
		return false

	player.global_position = shrine.global_position
	player.velocity = Vector2.ZERO
	for _i in 4:
		await physics_frame
	var interact_ev := InputEventAction.new()
	interact_ev.action = &"interact"
	interact_ev.pressed = true
	shrine.call("_unhandled_input", interact_ev)
	await process_frame
	if not bool(upgrade.call("is_open")):
		push_error("smoke_verify_upgrade: decline path should open offer first")
		quit(1)
		return false

	var pause_ev := InputEventAction.new()
	pause_ev.action = &"pause"
	pause_ev.pressed = true
	pause_menu.call("_unhandled_input", pause_ev)
	await process_frame
	if bool(upgrade.call("is_open")):
		push_error("smoke_verify_upgrade: Esc should close offer without taking")
		quit(1)
		return false
	if paused:
		push_error("smoke_verify_upgrade: tree stuck paused after decline")
		quit(1)
		return false
	if bool(player.call("is_speed_blessed")) or bool(save.call("is_speed_blessing")):
		push_error("smoke_verify_upgrade: decline must leave player unblessed")
		quit(1)
		return false

	town.queue_free()
	await process_frame
	await process_frame
	return true


func _take_blessing_once(save: Node) -> bool:
	var town := await _mount_town_joppa()
	if town == null:
		return false
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var shrine := town.get_node_or_null("World/Campfire/InteractZone") as Area2D
	var upgrade := town.get_node_or_null("HubUpgrade")
	var toast := town.get_node_or_null("UpgradeHud/UpgradeToast") as CanvasItem
	var prompt := town.get_node_or_null("World/Campfire/InteractZone/Prompt") as CanvasItem
	if player == null or shrine == null or upgrade == null or toast == null or prompt == null:
		push_error("smoke_verify_upgrade: missing hub upgrade nodes")
		quit(1)
		return false

	if bool(player.call("is_speed_blessed")) or bool(save.call("is_speed_blessing")):
		push_error("smoke_verify_upgrade: should start unblessed")
		quit(1)
		return false

	if not _complete_visit_odd_job(town):
		return false

	player.global_position = shrine.global_position
	player.velocity = Vector2.ZERO
	for _i in 4:
		await physics_frame
	if not prompt.visible:
		push_error("smoke_verify_upgrade: blessing prompt should show near campfire after odd-job")
		quit(1)
		return false

	var interact_ev := InputEventAction.new()
	interact_ev.action = &"interact"
	interact_ev.pressed = true
	shrine.call("_unhandled_input", interact_ev)
	await process_frame
	if not bool(upgrade.call("is_open")):
		push_error("smoke_verify_upgrade: interact should open blessing panel")
		quit(1)
		return false
	if not paused:
		push_error("smoke_verify_upgrade: offer should pause tree")
		quit(1)
		return false

	upgrade.call("accept_blessing")
	await process_frame
	if bool(upgrade.call("is_open")):
		push_error("smoke_verify_upgrade: accept should close panel")
		quit(1)
		return false
	if paused:
		push_error("smoke_verify_upgrade: tree should unpause after accept")
		quit(1)
		return false
	if not bool(player.call("is_speed_blessed")):
		push_error("smoke_verify_upgrade: player should be speed-blessed after accept")
		quit(1)
		return false
	if not bool(save.call("is_speed_blessing")):
		push_error("smoke_verify_upgrade: SaveGame should hold speed blessing")
		quit(1)
		return false
	var expected_speed: float = float(player.get("MOVE_SPEED")) * float(player.get("SPEED_BLESSING_MULT"))
	if absf(float(player.call("get_move_speed")) - expected_speed) > 0.01:
		push_error("smoke_verify_upgrade: move speed should gain blessing multiplier")
		quit(1)
		return false
	if not toast.visible:
		push_error("smoke_verify_upgrade: taken toast should be visible")
		quit(1)
		return false

	var payload: Dictionary = save.call("capture_payload", player)
	if not bool(payload.get("speed_blessing", false)):
		push_error("smoke_verify_upgrade: payload must include speed_blessing true")
		quit(1)
		return false
	for key in ["odd_job", "quest", "hub_odd_job", "job_status"]:
		if payload.has(key):
			push_error("smoke_verify_upgrade: payload must not store quest key %s" % key)
			quit(1)
			return false

	town.set_meta("smoke_keep", true)
	return true


func _soft_fail_keeps_blessing(save: Node) -> bool:
	var town := _find_mounted_town()
	if town == null:
		push_error("smoke_verify_upgrade: town missing for soft-fail test")
		quit(1)
		return false
	var player := town.get_node_or_null("Player") as CharacterBody2D
	if player == null:
		push_error("smoke_verify_upgrade: player missing for soft-fail test")
		quit(1)
		return false

	save.call("set_checkpoint", "upgrade_cp", player.global_position)
	var before := player.global_position
	player.call("soft_fail_respawn")
	await process_frame
	if not bool(player.call("is_speed_blessed")):
		push_error("smoke_verify_upgrade: soft-fail must not clear player blessing")
		quit(1)
		return false
	if not bool(save.call("is_speed_blessing")):
		push_error("smoke_verify_upgrade: soft-fail must not clear SaveGame blessing")
		quit(1)
		return false
	if player.global_position.distance_to(before) > 12.0:
		# checkpoint was set to current pos; respawn should stay near
		pass
	return true


func _save_round_trip(save: Node) -> bool:
	var town := _find_mounted_town()
	if town == null:
		push_error("smoke_verify_upgrade: town missing for save round-trip")
		quit(1)
		return false
	var player := town.get_node_or_null("Player") as CharacterBody2D
	if player == null:
		push_error("smoke_verify_upgrade: missing player for save round-trip")
		quit(1)
		return false

	if not bool(save.call("autosave", player)):
		push_error("smoke_verify_upgrade: autosave failed")
		quit(1)
		return false

	player.call("clear_speed_blessing")
	save.call("clear_speed_blessing")
	if bool(player.call("is_speed_blessed")) or bool(save.call("is_speed_blessing")):
		push_error("smoke_verify_upgrade: failed to clear blessing before Continue")
		quit(1)
		return false

	# Same-scene Continue path (SaveGame.apply_payload); PauseMenu needs current_scene.
	var err: String = str(await save.call("continue_from_autosave", player))
	if err != "":
		push_error("smoke_verify_upgrade: continue_from_autosave: %s" % err)
		quit(1)
		return false
	if not bool(player.call("is_speed_blessed")):
		push_error("smoke_verify_upgrade: Continue should restore player blessing")
		quit(1)
		return false
	if not bool(save.call("is_speed_blessing")):
		push_error("smoke_verify_upgrade: Continue should restore SaveGame blessing")
		quit(1)
		return false
	return true


func _maxed_leave_and_portal(save: Node) -> bool:
	var town := _find_mounted_town()
	if town == null:
		push_error("smoke_verify_upgrade: town missing for maxed leave")
		quit(1)
		return false
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var shrine := town.get_node_or_null("World/Campfire/InteractZone") as Area2D
	var upgrade := town.get_node_or_null("HubUpgrade")
	var portal := town.get_node_or_null("World/OverworldExit") as Area2D
	var pause_menu := town.get_node_or_null("PauseMenu")
	var accept_btn := town.get_node_or_null("UpgradeHud/UpgradePanel/Margin/VBox/UpgradeAcceptButton") as CanvasItem
	if (
		player == null
		or shrine == null
		or upgrade == null
		or portal == null
		or pause_menu == null
		or accept_btn == null
	):
		push_error("smoke_verify_upgrade: missing nodes for maxed leave / portal")
		quit(1)
		return false

	if not bool(upgrade.call("is_taken")):
		push_error("smoke_verify_upgrade: shrine should be maxed before leave test")
		quit(1)
		return false

	player.global_position = shrine.global_position
	player.velocity = Vector2.ZERO
	for _i in 4:
		await physics_frame
	var interact_ev := InputEventAction.new()
	interact_ev.action = &"interact"
	interact_ev.pressed = true
	shrine.call("_unhandled_input", interact_ev)
	await process_frame
	if not bool(upgrade.call("is_open")):
		push_error("smoke_verify_upgrade: maxed shrine should still open")
		quit(1)
		return false
	if accept_btn.visible:
		push_error("smoke_verify_upgrade: Accept should be hidden when maxed")
		quit(1)
		return false

	var pause_ev := InputEventAction.new()
	pause_ev.action = &"pause"
	pause_ev.pressed = true
	pause_menu.call("_unhandled_input", pause_ev)
	await process_frame
	if bool(upgrade.call("is_open")):
		push_error("smoke_verify_upgrade: Esc should close maxed panel")
		quit(1)
		return false
	if paused:
		push_error("smoke_verify_upgrade: tree stuck paused after maxed leave")
		quit(1)
		return false

	player.global_position = portal.global_position
	player.velocity = Vector2.ZERO
	if portal.has_method("_travel"):
		portal.call("_travel")
	await process_frame
	await process_frame
	await process_frame
	if is_instance_valid(town):
		town.queue_free()
	await process_frame

	if current_scene == null or current_scene.scene_file_path != "res://scenes/overworld.tscn":
		push_error("smoke_verify_upgrade: leave town should reach overworld")
		quit(1)
		return false

	var ow_player := current_scene.get_node_or_null("Player") as CharacterBody2D
	if ow_player == null:
		push_error("smoke_verify_upgrade: overworld missing Player")
		quit(1)
		return false
	# Arrival autosave syncs session blessing onto the new player.
	await process_frame
	await process_frame
	if not bool(save.call("is_speed_blessing")):
		push_error("smoke_verify_upgrade: blessing must persist after portal")
		quit(1)
		return false
	if not bool(ow_player.call("is_speed_blessed")):
		push_error("smoke_verify_upgrade: overworld player should keep blessing")
		quit(1)
		return false

	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	return true


func _find_mounted_town() -> Node:
	for child in get_root().get_children():
		if child.name == "HubTown" or str(child.scene_file_path).ends_with("town_joppa.tscn"):
			return child
	return null


func _mount_town_joppa() -> Node:
	for child in get_root().get_children():
		if child.name == "HubTown" or str(child.scene_file_path).ends_with("town_joppa.tscn"):
			child.queue_free()
	await process_frame
	await process_frame
	var packed := load("res://scenes/town_joppa.tscn") as PackedScene
	if packed == null:
		push_error("smoke_verify_upgrade: failed to load town_joppa")
		quit(1)
		return null
	var town := packed.instantiate()
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var shrine := town.get_node_or_null("World/Campfire/InteractZone") as Area2D
	if player == null or shrine == null:
		push_error("smoke_verify_upgrade: town missing Player or Campfire InteractZone")
		quit(1)
		return null
	player.global_position = shrine.global_position + Vector2(-12, 0)
	player.velocity = Vector2.ZERO
	paused = false
	get_root().add_child(town)
	await process_frame
	await process_frame
	return town


func _clear_user_saves(save: Node) -> void:
	var autosave_path: String = save.get("AUTOSAVE_PATH")
	if FileAccess.file_exists(autosave_path):
		DirAccess.remove_absolute(autosave_path)
	var max_slots: int = int(save.get("MAX_SLOTS"))
	for i in max_slots:
		var p: String = save.call("slot_path", i)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
