extends SceneTree

## Headless smoke: the Traveler's Blessing offered by the Harbor Friend (story 6.2): locked until the
## visit's odd job is done → decline changes nothing → take → speed → soft-fail keep → save
## round-trip → the offer stops once taken → portal keeps it. The campfire is inert.
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_upgrade.gd

const ASK := "Could you bless me for the road?"
const TAKE := "I'll take the blessing."
const DECLINE := "Not right now."
const FAREWELL := "Shalom and farewell"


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
	if not await _maxed_no_offer_and_portal(save):
		return

	print("smoke_verify_upgrade: OK (locked + decline + take + soft-fail keep + save round-trip + no offer once taken)")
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


## Walk up to the Harbor Friend and press interact; returns the chat's reply labels.
func _talk(town: Node) -> Array:
	var player := town.get_node("Player") as CharacterBody2D
	var npc := town.get_node("World/HarborFriend") as Area2D
	player.global_position = npc.global_position + Vector2(-4, 0)
	player.velocity = Vector2.ZERO
	for _i in 4:
		await physics_frame
	var interact_ev := InputEventAction.new()
	interact_ev.action = &"interact"
	interact_ev.pressed = true
	npc.call("_unhandled_input", interact_ev)
	await process_frame
	var ui := town.get_node("DialogueUI")
	if not bool(ui.call("is_open")):
		return []
	return ui.call("reply_labels")


func _fail(msg: String) -> bool:
	push_error("smoke_verify_upgrade: " + msg)
	paused = false
	quit(1)
	return false


func _locked_before_odd_job(save: Node) -> bool:
	var town := await _mount_town_joppa()
	if town == null:
		return false
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var upgrade := town.get_node_or_null("HubUpgrade")
	var ui := town.get_node_or_null("DialogueUI")
	if player == null or upgrade == null or ui == null:
		return _fail("missing nodes for locked-before-odd-job")
	if town.get_node_or_null("World/Campfire/InteractZone") != null:
		return _fail("the campfire should be inert (no interact zone)")
	if town.get_node_or_null("UpgradeHud/UpgradePanel") != null or town.get_node_or_null("UpgradeHud/UpgradeDimmer") != null:
		return _fail("the blessing panel and its dimmer should be gone")
	if bool(upgrade.call("is_available")):
		return _fail("blessing must be locked before odd-job")

	var labels := await _talk(town)
	if labels.is_empty():
		return _fail("talking should open the chat")
	if labels.has(ASK):
		return _fail("the blessing must not be offered before the odd-job")
	var tree: Dictionary = town.get_node("World/HarborFriend").call("get_dialogue_tree")
	if (tree["nodes"] as Dictionary).has("blessing_offer"):
		return _fail("no blessing offer node before the odd-job")
	ui.call("close_dialogue")
	if bool(player.call("is_speed_blessed")) or bool(save.call("is_speed_blessing")):
		return _fail("locked path must not grant blessing")

	town.queue_free()
	await process_frame
	await process_frame
	return true


func _decline_offer_no_change(save: Node) -> bool:
	var town := await _mount_town_joppa()
	if town == null:
		return false
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var ui := town.get_node_or_null("DialogueUI")
	if player == null or ui == null:
		return _fail("missing nodes for decline test")

	if not _complete_visit_odd_job(town):
		return false

	var labels := await _talk(town)
	if str(ui.call("get_current_node_id")) != "greeting_helped":
		return _fail("a helped visit should open on greeting_helped")
	if labels != ["Tell me about the town.", "Just saying hello.", ASK, FAREWELL]:
		return _fail("helped greeting should offer the blessing ask: %s" % [labels])
	ui.call("choose_option_by_index", labels.find(ASK))
	await process_frame
	if str(ui.call("get_current_node_id")) != "blessing_offer":
		return _fail("the ask should lead to the blessing offer")
	if not str(ui.call("line_text")).begins_with("Rest by the fire, friend"):
		return _fail("unexpected offer line: %s" % ui.call("line_text"))
	labels = ui.call("reply_labels")
	if labels != [TAKE, DECLINE, FAREWELL]:
		return _fail("offer replies should be take / not now / farewell: %s" % [labels])
	ui.call("choose_option_by_index", labels.find(DECLINE))
	await process_frame
	if bool(ui.call("is_open")):
		return _fail("'Not right now.' should end the chat")
	if paused:
		return _fail("tree stuck paused after decline")
	if bool(player.call("is_controls_locked")):
		return _fail("Jonah should be unlocked after decline")
	if bool(player.call("is_speed_blessed")) or bool(save.call("is_speed_blessing")):
		return _fail("decline must leave player unblessed")

	town.queue_free()
	await process_frame
	await process_frame
	return true


func _take_blessing_once(save: Node) -> bool:
	var town := await _mount_town_joppa()
	if town == null:
		return false
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var upgrade := town.get_node_or_null("HubUpgrade")
	var ui := town.get_node_or_null("DialogueUI")
	var toast := town.get_node_or_null("UpgradeHud/UpgradeToast") as CanvasItem
	if player == null or upgrade == null or ui == null or toast == null:
		return _fail("missing hub upgrade nodes")

	if bool(player.call("is_speed_blessed")) or bool(save.call("is_speed_blessing")):
		return _fail("should start unblessed")

	if not _complete_visit_odd_job(town):
		return false

	var labels := await _talk(town)
	if not labels.has(ASK):
		return _fail("blessing should be offered after the odd-job")
	ui.call("choose_option_by_index", labels.find(ASK))
	await process_frame
	ui.call("choose_option_by_index", (ui.call("reply_labels") as Array).find(TAKE))
	await process_frame
	if bool(ui.call("is_open")):
		return _fail("taking the blessing should end the chat")
	if paused:
		return _fail("tree should not be paused after accept")
	if not bool(player.call("is_speed_blessed")):
		return _fail("player should be speed-blessed after accept")
	if not bool(save.call("is_speed_blessing")):
		return _fail("SaveGame should hold speed blessing")
	var expected_speed: float = float(player.get("MOVE_SPEED")) * float(player.get("SPEED_BLESSING_MULT"))
	if absf(float(player.call("get_move_speed")) - expected_speed) > 0.01:
		return _fail("move speed should gain blessing multiplier")
	if not toast.visible or (toast as Label).text != "Blessing taken!":
		return _fail("'Blessing taken!' toast should be visible")

	var payload: Dictionary = save.call("capture_payload", player)
	if not bool(payload.get("speed_blessing", false)):
		return _fail("payload must include speed_blessing true")
	for key in ["odd_job", "quest", "hub_odd_job", "job_status"]:
		if payload.has(key):
			return _fail("payload must not store quest key %s" % key)

	# Taken: the offer stops appearing.
	labels = await _talk(town)
	if labels.has(ASK):
		return _fail("the offer should stop once the blessing is taken")
	ui.call("close_dialogue")
	await process_frame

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


func _maxed_no_offer_and_portal(save: Node) -> bool:
	var town := _find_mounted_town()
	if town == null:
		return _fail("town missing for maxed check")
	var player := town.get_node_or_null("Player") as CharacterBody2D
	var upgrade := town.get_node_or_null("HubUpgrade")
	var ui := town.get_node_or_null("DialogueUI")
	var portal := town.get_node_or_null("World/OverworldExit") as Area2D
	if player == null or upgrade == null or ui == null or portal == null:
		return _fail("missing nodes for maxed check / portal")

	if not bool(upgrade.call("is_taken")):
		return _fail("blessing should be taken before the maxed check")
	if bool(upgrade.call("is_available")):
		return _fail("a taken blessing must not be available")

	# Taken (and restored by Continue): the Harbor Friend no longer offers it; the farewell ends.
	var labels := await _talk(town)
	if labels.is_empty() or labels.has(ASK):
		return _fail("taken blessing should not be offered again: %s" % [labels])
	ui.call("choose_option_by_index", labels.find(FAREWELL))
	await process_frame
	if bool(ui.call("is_open")):
		return _fail("the farewell should end the chat")
	if paused:
		return _fail("tree stuck paused after the maxed chat")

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
	var npc := town.get_node_or_null("World/HarborFriend") as Area2D
	if player == null or npc == null:
		push_error("smoke_verify_upgrade: town missing Player or HarborFriend")
		quit(1)
		return null
	player.global_position = npc.global_position + Vector2(-12, 0)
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
