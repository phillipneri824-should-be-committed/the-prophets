extends SceneTree

## Headless smoke: town NPC dialogue branch/close + attack does not remove NPC.
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_dialogue.gd


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	if not InputMap.has_action(&"interact"):
		push_error("smoke_verify_dialogue: InputMap missing interact")
		quit(1)
		return

	var packed := load("res://scenes/town_joppa.tscn") as PackedScene
	if packed == null:
		push_error("smoke_verify_dialogue: failed to load town_joppa")
		quit(1)
		return

	var town := packed.instantiate()
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var npc := town.get_node_or_null("World/HarborFriend") as Area2D
	var ui := town.get_node_or_null("DialogueUI")
	if player == null or npc == null or ui == null:
		push_error("smoke_verify_dialogue: missing Player, HarborFriend, or DialogueUI")
		quit(1)
		return

	# Set position before the player enters the tree so exit portals do not fire travel.
	player.global_position = npc.global_position + Vector2(-12, 0)
	player.velocity = Vector2.ZERO
	get_root().add_child(town)
	await process_frame
	await process_frame

	if npc.has_method("receive_hit"):
		push_error("smoke_verify_dialogue: NPC must not implement receive_hit")
		quit(1)
		return
	if not npc.has_method("react_to_hit"):
		push_error("smoke_verify_dialogue: NPC missing react_to_hit")
		quit(1)
		return

	var tree: Dictionary = npc.call("get_dialogue_tree")
	if tree.is_empty():
		push_error("smoke_verify_dialogue: dialogue tree empty")
		quit(1)
		return

	var prompt := npc.get_node_or_null("Prompt") as CanvasItem
	player.global_position = npc.global_position + Vector2(-4, 0)
	player.velocity = Vector2.ZERO
	await physics_frame
	await physics_frame
	if prompt == null or not prompt.visible:
		push_error("smoke_verify_dialogue: interact prompt should show in zone")
		quit(1)
		return
	var interact_ev := InputEventAction.new()
	interact_ev.action = &"interact"
	interact_ev.pressed = true
	npc.call("_unhandled_input", interact_ev)
	await process_frame
	if not bool(ui.call("is_open")):
		push_error("smoke_verify_dialogue: interact should open dialogue")
		quit(1)
		return
	if not paused:
		push_error("smoke_verify_dialogue: dialogue should pause tree")
		quit(1)
		return
	if prompt.visible:
		push_error("smoke_verify_dialogue: prompt should hide while dialogue open")
		quit(1)
		return

	if str(ui.call("get_current_node_id")) != "greeting":
		push_error("smoke_verify_dialogue: expected start node greeting")
		quit(1)
		return

	if not bool(ui.call("choose_option_by_index", 0)):
		push_error("smoke_verify_dialogue: could not choose branch option")
		quit(1)
		return
	await process_frame
	if str(ui.call("get_current_node_id")) != "town_lore":
		push_error("smoke_verify_dialogue: expected branch node town_lore")
		quit(1)
		return

	if not bool(ui.call("choose_option_by_index", 0)):
		push_error("smoke_verify_dialogue: could not end dialogue via choice")
		quit(1)
		return
	await process_frame
	if bool(ui.call("is_open")):
		push_error("smoke_verify_dialogue: dialogue should close after end choice")
		quit(1)
		return
	if paused:
		push_error("smoke_verify_dialogue: tree should unpause after close")
		quit(1)
		return

	# Esc cancel path
	ui.call("open_dialogue", tree, "Harbor Friend")
	await process_frame
	var pause_menu := town.get_node_or_null("PauseMenu")
	if pause_menu == null:
		push_error("smoke_verify_dialogue: missing PauseMenu for Esc cancel")
		quit(1)
		return
	var pause_ev := InputEventAction.new()
	pause_ev.action = &"pause"
	pause_ev.pressed = true
	pause_menu.call("_unhandled_input", pause_ev)
	await process_frame
	if bool(ui.call("is_open")):
		push_error("smoke_verify_dialogue: Esc should cancel dialogue")
		quit(1)
		return
	if paused:
		push_error("smoke_verify_dialogue: tree stuck paused after Esc cancel")
		quit(1)
		return

	# Missing node should close cleanly
	var bad_tree := tree.duplicate(true)
	bad_tree["nodes"] = tree["nodes"].duplicate(true)
	var greeting: Dictionary = bad_tree["nodes"]["greeting"].duplicate(true)
	var choices: Array = greeting["choices"].duplicate(true)
	choices[0] = {"label": "broken", "next": "missing_node_xyz"}
	greeting["choices"] = choices
	bad_tree["nodes"]["greeting"] = greeting
	ui.call("open_dialogue", bad_tree, "Harbor Friend")
	await process_frame
	if not bool(ui.call("choose_option_by_index", 0)):
		push_error("smoke_verify_dialogue: broken branch choice failed")
		quit(1)
		return
	await process_frame
	if bool(ui.call("is_open")):
		push_error("smoke_verify_dialogue: missing node should close dialogue")
		quit(1)
		return

	# Attack NPC (same verb as demon); must remain in scene.
	player.global_position = npc.global_position + Vector2(18, 0)
	player.velocity = Vector2.ZERO
	player.set("_facing", -1.0)
	player.set("_facing_dir", Vector2.LEFT)
	var annoyance_before: int = int(npc.call("get_annoyance"))
	if not bool(player.call("try_attack")):
		push_error("smoke_verify_dialogue: attack should start")
		quit(1)
		return
	for _i in 28:
		await physics_frame
	if not is_instance_valid(npc) or npc.get_parent() == null:
		push_error("smoke_verify_dialogue: NPC removed by attack")
		quit(1)
		return
	var annoyance_after: int = int(npc.call("get_annoyance"))
	if annoyance_after <= annoyance_before:
		push_error("smoke_verify_dialogue: NPC should react_to_hit")
		quit(1)
		return

	print("smoke_verify_dialogue: OK (branch + close + unharmable)")
	quit(0)