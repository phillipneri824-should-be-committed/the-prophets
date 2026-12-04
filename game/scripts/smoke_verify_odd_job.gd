extends SceneTree

## Headless smoke: hub odd-job accept → complete → done; farewell mid-offer stays idle; abandon on
## leave; no re-accept when done. Choices go through the chat reply list (story 6.2).
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_odd_job.gd


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	if not InputMap.has_action(&"interact"):
		push_error("smoke_verify_odd_job: InputMap missing interact")
		quit(1)
		return

	if not await _accept_and_complete():
		return
	if not await _cancel_talk_stays_idle():
		return
	if not await _abandon_on_leave():
		return
	if not await _resume_does_not_restore_job():
		return
	if not await _no_reaccept_after_complete():
		return

	print("smoke_verify_odd_job: OK (accept + complete + cancel + abandon + resume + no re-accept)")
	quit(0)


func _accept_and_complete() -> bool:
	var town := await _mount_town_joppa()
	if town == null:
		return false
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var npc := town.get_node_or_null("World/HarborFriend") as Area2D
	var ui := town.get_node_or_null("DialogueUI")
	var odd_job := town.get_node_or_null("HubOddJob")
	var crate_zone := town.get_node_or_null("World/SupplyCrate/InteractZone") as Area2D
	var toast := town.get_node_or_null("OddJobHud/OddJobToast") as CanvasItem
	if (
		player == null
		or npc == null
		or ui == null
		or odd_job == null
		or crate_zone == null
		or toast == null
	):
		push_error("smoke_verify_odd_job: missing hub nodes")
		quit(1)
		return false

	await _open_npc_dialogue(npc, player, ui)
	if int(odd_job.call("get_status")) != 0:
		push_error("smoke_verify_odd_job: should start idle")
		quit(1)
		return false

	# Third greeting choice: odd-job offer (indices 0/1 stay lore/hello).
	if not bool(ui.call("choose_option_by_index", 2)):
		push_error("smoke_verify_odd_job: could not pick odd-job offer")
		quit(1)
		return false
	await process_frame
	if not bool(ui.call("choose_option_by_index", 0)):
		push_error("smoke_verify_odd_job: could not accept odd-job")
		quit(1)
		return false
	await process_frame
	if bool(ui.call("is_open")):
		push_error("smoke_verify_odd_job: dialogue should close after accept")
		quit(1)
		return false
	if int(odd_job.call("get_status")) != 1:
		push_error("smoke_verify_odd_job: job should be active after accept")
		quit(1)
		return false

	player.global_position = crate_zone.global_position
	player.velocity = Vector2.ZERO
	for _i in 4:
		await physics_frame
	var crate_prompt := crate_zone.get_node_or_null("Prompt") as CanvasItem
	if crate_prompt == null or not crate_prompt.visible:
		push_error("smoke_verify_odd_job: crate prompt should show when job active")
		quit(1)
		return false

	var interact_ev := InputEventAction.new()
	interact_ev.action = &"interact"
	interact_ev.pressed = true
	crate_zone.call("_unhandled_input", interact_ev)
	await process_frame
	if int(odd_job.call("get_status")) != 2:
		push_error("smoke_verify_odd_job: job should be completed after crate interact")
		quit(1)
		return false
	if not toast.visible:
		push_error("smoke_verify_odd_job: done toast should be visible")
		quit(1)
		return false

	town.queue_free()
	await process_frame
	return true


func _cancel_talk_stays_idle() -> bool:
	var town := await _mount_town_joppa()
	if town == null:
		return false
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var npc := town.get_node_or_null("World/HarborFriend") as Area2D
	var ui := town.get_node_or_null("DialogueUI")
	var odd_job := town.get_node_or_null("HubOddJob")
	var pause_menu := town.get_node_or_null("PauseMenu")
	if player == null or npc == null or ui == null or odd_job == null or pause_menu == null:
		push_error("smoke_verify_odd_job: missing nodes for cancel talk")
		quit(1)
		return false

	await _open_npc_dialogue(npc, player, ui)
	if not bool(ui.call("choose_option_by_index", 2)):
		push_error("smoke_verify_odd_job: cancel path could not open offer")
		quit(1)
		return false
	await process_frame
	if str(ui.call("get_current_node_id")) != "odd_job_offer":
		push_error("smoke_verify_odd_job: cancel path should be on odd_job_offer")
		quit(1)
		return false

	# "Shalom and farewell" (last reply) ends the chat mid-offer without accepting.
	var labels: Array = ui.call("reply_labels")
	if labels.back() != "Shalom and farewell":
		push_error("smoke_verify_odd_job: offer should end with the farewell reply")
		quit(1)
		return false
	if not bool(ui.call("choose_option_by_index", labels.size() - 1)):
		push_error("smoke_verify_odd_job: could not pick the farewell")
		quit(1)
		return false
	await process_frame
	if bool(ui.call("is_open")):
		push_error("smoke_verify_odd_job: farewell should end the mid-offer chat")
		quit(1)
		return false
	if int(odd_job.call("get_status")) != 0:
		push_error("smoke_verify_odd_job: cancel mid-offer should leave job idle")
		quit(1)
		return false
	if paused:
		push_error("smoke_verify_odd_job: tree stuck paused after cancel talk")
		quit(1)
		return false

	town.queue_free()
	await process_frame
	return true


func _abandon_on_leave() -> bool:
	var town := await _mount_town_joppa()
	if town == null:
		return false
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var npc := town.get_node_or_null("World/HarborFriend") as Area2D
	var ui := town.get_node_or_null("DialogueUI")
	var odd_job := town.get_node_or_null("HubOddJob")
	var portal := town.get_node_or_null("World/OverworldExit") as Area2D
	if player == null or npc == null or ui == null or odd_job == null or portal == null:
		push_error("smoke_verify_odd_job: missing nodes for abandon test")
		quit(1)
		return false

	await _open_npc_dialogue(npc, player, ui)
	if not bool(ui.call("is_open")):
		push_error("smoke_verify_odd_job: abandon path dialogue should open")
		quit(1)
		return false
	if not bool(ui.call("choose_option_by_index", 2)):
		push_error("smoke_verify_odd_job: abandon path could not open offer")
		quit(1)
		return false
	await process_frame
	if not bool(ui.call("choose_option_by_index", 0)):
		push_error("smoke_verify_odd_job: abandon path could not accept")
		quit(1)
		return false
	await process_frame
	if int(odd_job.call("get_status")) != 1:
		push_error("smoke_verify_odd_job: abandon path job not active")
		quit(1)
		return false

	player.global_position = portal.global_position
	player.velocity = Vector2.ZERO
	if portal.has_method("_travel"):
		portal.call("_travel")
	await process_frame
	await process_frame
	await process_frame
	town.queue_free()
	await process_frame

	if current_scene == null or current_scene.scene_file_path != "res://scenes/overworld.tscn":
		push_error("smoke_verify_odd_job: leave town should reach overworld")
		quit(1)
		return false

	if current_scene != null:
		current_scene.queue_free()
		await process_frame
	return true


func _resume_does_not_restore_job() -> bool:
	for child in get_root().get_children():
		if child.name == "HubTown":
			child.queue_free()
	await process_frame
	var mount_err := change_scene_to_file("res://scenes/town_joppa.tscn")
	if mount_err != OK:
		push_error("smoke_verify_odd_job: mount town for same-scene Continue failed")
		quit(1)
		return false
	await process_frame
	await process_frame

	var scene := current_scene
	if scene == null:
		push_error("smoke_verify_odd_job: no scene after town change")
		quit(1)
		return false
	var player := scene.get_node_or_null("Player") as CharacterBody2D
	var npc := scene.get_node_or_null("World/HarborFriend") as Area2D
	var ui := scene.get_node_or_null("DialogueUI")
	var odd_job := scene.get_node_or_null("HubOddJob")
	var pause_menu := scene.get_node_or_null("PauseMenu")
	if player == null or npc == null or ui == null or odd_job == null or pause_menu == null:
		push_error("smoke_verify_odd_job: missing nodes for resume test")
		quit(1)
		return false

	await _open_npc_dialogue(npc, player, ui)
	if not bool(ui.call("choose_option_by_index", 2)):
		push_error("smoke_verify_odd_job: resume setup offer failed")
		quit(1)
		return false
	await process_frame
	if not bool(ui.call("choose_option_by_index", 0)):
		push_error("smoke_verify_odd_job: resume setup accept failed")
		quit(1)
		return false
	await process_frame
	if int(odd_job.call("get_status")) != 1:
		push_error("smoke_verify_odd_job: resume setup job not active")
		quit(1)
		return false

	var save := get_root().get_node_or_null("SaveGame")
	if save == null:
		push_error("smoke_verify_odd_job: SaveGame autoload missing")
		quit(1)
		return false
	var payload: Dictionary = save.call("capture_payload", player)
	for key in ["odd_job", "quest", "hub_odd_job", "job_status"]:
		if payload.has(key):
			push_error("smoke_verify_odd_job: save payload must not store quest key %s" % key)
			quit(1)
			return false

	if not bool(save.call("autosave", player)):
		push_error("smoke_verify_odd_job: resume test autosave failed")
		quit(1)
		return false

	await pause_menu.call("_on_continue_pressed")
	if not is_instance_valid(pause_menu):
		push_error("smoke_verify_odd_job: pause menu freed during same-scene Continue")
		quit(1)
		return false
	if int(odd_job.call("get_status")) != 0:
		push_error("smoke_verify_odd_job: same-scene Continue must abandon active job")
		quit(1)
		return false

	if scene != null:
		scene.queue_free()
		await process_frame
	return true


func _no_reaccept_after_complete() -> bool:
	var town := await _mount_town_joppa()
	if town == null:
		return false
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var npc := town.get_node_or_null("World/HarborFriend") as Area2D
	var ui := town.get_node_or_null("DialogueUI")
	var odd_job := town.get_node_or_null("HubOddJob")
	var crate_zone := town.get_node_or_null("World/SupplyCrate/InteractZone") as Area2D
	if player == null or npc == null or ui == null or odd_job == null or crate_zone == null:
		push_error("smoke_verify_odd_job: missing nodes for re-accept test")
		quit(1)
		return false

	await _open_npc_dialogue(npc, player, ui)
	if not bool(ui.call("choose_option_by_index", 2)):
		push_error("smoke_verify_odd_job: re-accept setup failed")
		quit(1)
		return false
	await process_frame
	if not bool(ui.call("choose_option_by_index", 0)):
		push_error("smoke_verify_odd_job: re-accept setup accept failed")
		quit(1)
		return false
	await process_frame

	player.global_position = crate_zone.global_position
	player.velocity = Vector2.ZERO
	for _i in 4:
		await physics_frame
	var interact_ev := InputEventAction.new()
	interact_ev.action = &"interact"
	interact_ev.pressed = true
	crate_zone.call("_unhandled_input", interact_ev)
	await process_frame

	await _open_npc_dialogue(npc, player, ui)
	if str(ui.call("get_current_node_id")) != "greeting_helped":
		push_error("smoke_verify_odd_job: completed visit should use greeting_helped")
		quit(1)
		return false

	var tree: Dictionary = npc.call("get_dialogue_tree")
	var greeting: Dictionary = tree["nodes"]["greeting"]
	var choices: Array = greeting.get("choices", [])
	if choices.size() > 2:
		push_error("smoke_verify_odd_job: completed visit should not offer odd-job again")
		quit(1)
		return false

	town.queue_free()
	await process_frame
	return true


func _mount_town_joppa() -> Node:
	for child in get_root().get_children():
		if child.name == "HubTown":
			child.queue_free()
	await process_frame
	await process_frame
	var packed := load("res://scenes/town_joppa.tscn") as PackedScene
	if packed == null:
		push_error("smoke_verify_odd_job: failed to load town_joppa")
		quit(1)
		return null
	var town := packed.instantiate()
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var npc := town.get_node_or_null("World/HarborFriend") as Area2D
	if player == null or npc == null:
		push_error("smoke_verify_odd_job: town missing Player or HarborFriend")
		quit(1)
		return null
	player.global_position = npc.global_position + Vector2(-12, 0)
	player.velocity = Vector2.ZERO
	paused = false
	get_root().add_child(town)
	await process_frame
	await process_frame
	return town


func _open_npc_dialogue(npc: Area2D, player: CharacterBody2D, ui: Node):
	player.global_position = npc.global_position + Vector2(-4, 0)
	player.velocity = Vector2.ZERO
	for _i in 4:
		await physics_frame
	var interact_ev := InputEventAction.new()
	interact_ev.action = &"interact"
	interact_ev.pressed = true
	npc.call("_unhandled_input", interact_ev)
	await process_frame
	await process_frame