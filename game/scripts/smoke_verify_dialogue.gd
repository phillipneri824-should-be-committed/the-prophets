extends SceneTree

## Headless smoke: town chats in speaker bubbles (story 6.2).
## - the Harbor Friend's line shows in a bubble over him, tail at him; no dimmer, box or Leave button
## - Jonah is locked while a chat is open and the tree is never paused
## - pace: the first Enter finishes the line and shows ▼, the next shows Jonah's replies with
##   "Shalom and farewell" last; echo presses and presses inside the 0.25 s guard do nothing
## - Up/Down wrap; picking follows the branch; the farewell ends the chat and unlocks Jonah
## - bubbles stay on screen near the left, right and top edges (flipping below near the top)
## - Esc mid-type opens the pause menu with the type-out frozen; Resume continues the same line
## - Continue mid-chat closes the chat and unlocks Jonah
## - a missing node closes cleanly; the NPC stays unharmable
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_dialogue.gd

const TOWN := "res://scenes/town_joppa.tscn"
const FAREWELL := "Shalom and farewell"

var _autosave_backup: Variant = null


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	if not InputMap.has_action(&"interact"):
		_fail("InputMap missing interact")
		return
	var save := get_root().get_node_or_null("SaveGame")
	if save == null:
		_fail("SaveGame autoload missing")
		return
	_backup_autosave(save)

	if not await _mount():
		return
	if not await _check_open_and_pace():
		return
	if not await _check_branch():
		return
	if not await _check_edges():
		return
	if not await _check_pause_mid_type():
		return
	if not await _check_missing_node():
		return
	if not await _check_continue_mid_chat(save):
		return
	if not await _check_load_mid_chat(save):
		return
	if not await _check_outer_lock_kept():
		return
	if not await _check_unharmable():
		return

	_restore_autosave(save)
	print("smoke_verify_dialogue: OK (bubble over speaker + pace + guard + wrap + farewell + edges + pause freeze + Continue closes + unharmable)")
	quit(0)


func _check_open_and_pace() -> bool:
	var ui := _ui()
	var npc := _npc()
	var player := _player()
	for gone in ["Dimmer", "LeaveButton", "Panel", "Speaker", "Choices"]:
		if ui.find_child(gone, true, false) != null:
			return _fail("the old box piece %s should be gone" % gone)

	var prompt := npc.get_node_or_null("Prompt") as CanvasItem
	await _stand_by_npc()
	if prompt == null or not prompt.visible:
		return _fail("interact prompt should show in zone")
	await _press(&"interact")
	if not bool(ui.call("is_open")):
		return _fail("interact should open the chat")
	if paused:
		return _fail("a chat must not pause the tree")
	if prompt.visible:
		return _fail("prompt should hide while the chat is open")
	if str(ui.call("get_current_node_id")) != "greeting":
		return _fail("expected start node greeting")
	if not bool(player.call("is_controls_locked")):
		return _fail("Jonah should be locked during a chat")
	if not bool(ui.call("is_typing")):
		return _fail("the line should be typing out")

	# Bubble over the Harbor Friend, tail pointing at him, fully on screen.
	var bubble := ui.call("active_bubble") as Control
	var anchor := _head(npc)
	var tip: Vector2 = bubble.call("tail_tip")
	var rect: Rect2 = ui.call("bubble_rect")
	if tip.distance_to(anchor) > 2.0:
		return _fail("tail should point at the Harbor Friend (tip %s, head %s)" % [tip, anchor])
	if bool(bubble.call("is_flipped")) or rect.end.y > anchor.y:
		return _fail("the bubble should sit above the speaker")
	if not _on_screen(rect):
		return _fail("bubble off screen: %s" % rect)

	# Locked: no attack, no walking.
	if bool(player.call("try_attack")):
		return _fail("Jonah must not attack during a chat")
	var before := player.global_position
	Input.action_press(&"move_right")
	for _i in 10:
		await physics_frame
	Input.action_release(&"move_right")
	if player.global_position.distance_to(before) > 0.5:
		return _fail("Jonah must not walk during a chat")

	# First press finishes the line and shows ▼; an echo (held key) does nothing more.
	await _press(&"ui_accept")
	if bool(ui.call("is_typing")) or not bool(ui.call("is_line_done")):
		return _fail("first press should finish the line")
	if int(bubble.call("visible_characters")) != -1:
		return _fail("the whole line should show after the first press")
	await _press_echo_enter()
	if not bool(ui.call("is_line_done")):
		return _fail("a held (echo) Enter must not advance")

	# Next press: Jonah's replies, farewell last, cursor on the first, in his bubble.
	await _press(&"ui_accept")
	if not bool(ui.call("is_showing_replies")):
		return _fail("second press should show Jonah's replies")
	var labels: Array = ui.call("reply_labels")
	var expected := ["Tell me about the town.", "Just saying hello.", "Need a hand with anything?", FAREWELL]
	if labels != expected:
		return _fail("reply list %s, expected %s" % [labels, expected])
	if int(ui.call("selected_reply")) != 0:
		return _fail("cursor should start on the first reply")
	var reply_bubble := ui.call("active_bubble") as Control
	if reply_bubble == bubble:
		return _fail("replies should show in Jonah's own bubble")
	if (reply_bubble.call("tail_tip") as Vector2).distance_to(_head(player)) > 2.0:
		return _fail("reply bubble tail should point at Jonah")
	if not _on_screen(ui.call("bubble_rect")):
		return _fail("reply bubble off screen")

	# Mashed presses inside the guard pick nothing.
	await _press(&"ui_accept")
	await _press(&"ui_down")
	if not bool(ui.call("is_showing_replies")) or str(ui.call("get_current_node_id")) != "greeting":
		return _fail("a press inside the 0.25 s guard must not pick a reply")
	if int(ui.call("selected_reply")) != 0:
		return _fail("cursor must not move inside the guard")
	await create_timer(0.3).timeout

	# Cursor wraps both ways.
	await _press(&"ui_up")
	if int(ui.call("selected_reply")) != 3:
		return _fail("Up on the first reply should wrap to the last")
	await _press(&"ui_down")
	if int(ui.call("selected_reply")) != 0:
		return _fail("Down on the last reply should wrap to the first")
	await _press(&"ui_down")
	await _press(&"ui_accept")
	if str(ui.call("get_current_node_id")) != "hello_end":
		return _fail("picking 'Just saying hello.' should go to hello_end")

	# Farewell ends the chat and unlocks Jonah.
	await _press(&"ui_accept")
	await _press(&"ui_accept")
	if not bool(ui.call("is_showing_replies")):
		return _fail("hello_end should show its replies")
	labels = ui.call("reply_labels")
	if labels.back() != FAREWELL or labels.has("Leave (Esc)"):
		return _fail("every step should end with the farewell: %s" % [labels])
	await create_timer(0.3).timeout
	await _press(&"ui_up")
	await _press(&"ui_accept")
	if bool(ui.call("is_open")):
		return _fail("Shalom and farewell should end the chat")
	if bool(player.call("is_controls_locked")):
		return _fail("Jonah should be unlocked after the chat")
	if paused:
		return _fail("tree should not be paused after the chat")
	if not prompt.visible:
		return _fail("prompt should show again after the chat")
	before = player.global_position
	Input.action_press(&"move_right")
	for _i in 10:
		await physics_frame
	Input.action_release(&"move_right")
	if player.global_position.x <= before.x + 4.0:
		return _fail("Jonah should walk on after the chat")
	return true


func _check_branch() -> bool:
	var ui := _ui()
	await _stand_by_npc()
	await _press(&"interact")
	if not bool(ui.call("choose_option_by_index", 0)):
		return _fail("could not choose branch option")
	await process_frame
	if str(ui.call("get_current_node_id")) != "town_lore":
		return _fail("expected branch node town_lore")
	if not bool(ui.call("choose_option_by_index", 0)):
		return _fail("could not end the chat via a reply")
	await process_frame
	if bool(ui.call("is_open")):
		return _fail("chat should close after an ending reply")
	if bool(_player().call("is_controls_locked")):
		return _fail("Jonah should be unlocked after an ending reply")
	return true


func _check_edges() -> bool:
	var ui := _ui()
	await _stand_by_npc()
	await _press(&"interact")
	var bubble := ui.call("active_bubble") as Control
	var view := Rect2(0, 0, 640, 360)
	for anchor in [Vector2(20, 200), Vector2(620, 200), Vector2(320, 10), Vector2(16, 12)]:
		bubble.call("place", anchor, view)
		var rect: Rect2 = bubble.call("bubble_rect")
		if not _on_screen(rect):
			return _fail("bubble for %s should stay 6 px inside the screen: %s" % [anchor, rect])
		var tip: Vector2 = bubble.call("tail_tip")
		if absf(tip.x - anchor.x) > 1.0 and anchor.x > 17.0:
			return _fail("tail should stay under the speaker at %s (tip %s)" % [anchor, tip])
		var near_top: bool = anchor.y < 60.0
		if bool(bubble.call("is_flipped")) != near_top:
			return _fail("bubble should flip below only near the top (anchor %s)" % anchor)
		if near_top and not (tip.y < rect.position.y and rect.position.y > anchor.y):
			return _fail("flipped bubble should sit below the speaker with the tail up")
		if not near_top and not (tip.y > rect.end.y and rect.end.y < anchor.y):
			return _fail("bubble should sit above the speaker with the tail down")
	ui.call("close_dialogue")
	await process_frame
	return true


func _check_pause_mid_type() -> bool:
	var ui := _ui()
	var menu := current_scene.get_node("PauseMenu") as CanvasLayer
	await _stand_by_npc()
	await _press(&"interact")
	await create_timer(0.15).timeout
	var bubble := ui.call("active_bubble") as Control
	var line := str(ui.call("line_text"))
	await _press(&"pause")
	if not menu.visible or not paused:
		return _fail("Esc mid-chat should open the pause menu")
	if not bool(ui.call("is_open")):
		return _fail("Esc must not close the chat")
	if not bool(ui.call("is_typing")):
		return _fail("line should still be mid-type under the menu")
	var frozen := int(bubble.call("visible_characters"))
	await create_timer(0.4).timeout
	if int(bubble.call("visible_characters")) != frozen:
		return _fail("type-out should freeze while paused")
	await _press(&"pause")
	if menu.visible or paused:
		return _fail("Resume should close the menu")
	await create_timer(0.2).timeout
	if int(bubble.call("visible_characters")) <= frozen and bool(ui.call("is_typing")):
		return _fail("type-out should continue after Resume")
	if str(ui.call("line_text")) != line or str(ui.call("get_current_node_id")) != "greeting":
		return _fail("Resume should continue the same line")
	ui.call("close_dialogue")
	await process_frame
	return true


func _check_missing_node() -> bool:
	var ui := _ui()
	var tree: Dictionary = _npc().call("get_dialogue_tree")
	var bad_tree := tree.duplicate(true)
	var greeting: Dictionary = bad_tree["nodes"]["greeting"]
	greeting["choices"][0] = {"label": "broken", "next": "missing_node_xyz"}
	ui.call("open_dialogue", bad_tree, _npc())
	await process_frame
	if not bool(ui.call("choose_option_by_index", 0)):
		return _fail("broken branch choice failed")
	await process_frame
	if bool(ui.call("is_open")):
		return _fail("missing node should close the chat")
	if bool(_player().call("is_controls_locked")):
		return _fail("missing node close should unlock Jonah")
	return true


func _check_continue_mid_chat(save: Node) -> bool:
	var ui := _ui()
	var player := _player()
	var menu := current_scene.get_node("PauseMenu")
	if not bool(save.call("autosave", player)):
		return _fail("autosave failed")
	await _stand_by_npc()
	await _press(&"interact")
	if not bool(ui.call("is_open")):
		return _fail("chat should open before Continue")
	await menu.call("_on_continue_pressed")
	if bool(ui.call("is_open")):
		return _fail("Continue should close the chat")
	if bool(player.call("is_controls_locked")):
		return _fail("Continue should unlock Jonah")
	return true


## Loading a slot from the pause menu mid-chat closes the chat and unlocks Jonah. Borrows slot 5
## and puts its file back.
func _check_load_mid_chat(save: Node) -> bool:
	var ui := _ui()
	var player := _player()
	var menu := current_scene.get_node("PauseMenu")
	var slot := int(save.get("MAX_SLOTS")) - 1
	var path := str(save.call("slot_path", slot))
	var backup: Variant = FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else null
	var ok := await _load_mid_chat(save, ui, player, menu, slot)
	if backup == null:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	else:
		var file := FileAccess.open(path, FileAccess.WRITE)
		if file != null:
			file.store_buffer(backup)
			file.close()
	return ok


func _load_mid_chat(save: Node, ui: Node, player: CharacterBody2D, menu: Node, slot: int) -> bool:
	if not bool(save.call("save_to_slot", slot, "Smoke", player)):
		return _fail("save to slot failed")
	await _stand_by_npc()
	await _press(&"interact")
	if not bool(ui.call("is_open")):
		return _fail("chat should open before Load")
	await menu.call("_on_load_slot_pressed", slot)
	if bool(ui.call("is_open")):
		return _fail("Load should close the chat")
	if bool(player.call("is_controls_locked")):
		return _fail("Load should unlock Jonah")
	return true


## A chat opened while something else (a story scene) already locked Jonah leaves him locked.
func _check_outer_lock_kept() -> bool:
	var ui := _ui()
	var player := _player()
	player.call("set_controls_locked", true)
	ui.call("open_dialogue", _npc().call("get_dialogue_tree"), _npc())
	await process_frame
	if not bool(ui.call("is_open")):
		return _fail("chat should open while Jonah is locked")
	ui.call("close_dialogue")
	await process_frame
	if not bool(player.call("is_controls_locked")):
		return _fail("closing the chat must not undo a lock it did not set")
	player.call("set_controls_locked", false)
	return true


func _check_unharmable() -> bool:
	var npc := _npc()
	var player := _player()
	if npc.has_method("receive_hit"):
		return _fail("NPC must not implement receive_hit")
	if not npc.has_method("react_to_hit"):
		return _fail("NPC missing react_to_hit")
	player.global_position = npc.global_position + Vector2(18, 0)
	player.velocity = Vector2.ZERO
	player.set("_facing", -1.0)
	player.set("_facing_dir", Vector2.LEFT)
	var annoyance_before: int = int(npc.call("get_annoyance"))
	if not bool(player.call("try_attack")):
		return _fail("attack should start once the chat is over")
	for _i in 28:
		await physics_frame
	if not is_instance_valid(npc) or npc.get_parent() == null:
		return _fail("NPC removed by attack")
	if int(npc.call("get_annoyance")) <= annoyance_before:
		return _fail("NPC should react_to_hit")
	return true


func _mount() -> bool:
	if change_scene_to_file(TOWN) != OK:
		return _fail("could not load %s" % TOWN)
	await process_frame
	await process_frame
	await physics_frame
	if current_scene == null or _npc() == null or _ui() == null or _player() == null:
		return _fail("missing Player, HarborFriend or DialogueUI")
	return true


func _stand_by_npc() -> void:
	var player := _player()
	player.global_position = _npc().global_position + Vector2(-4, 0)
	player.velocity = Vector2.ZERO
	for _i in 4:
		await physics_frame
	await process_frame


func _head(node: Node2D) -> Vector2:
	return node.get_global_transform_with_canvas().origin + Vector2(0, -20)


func _on_screen(rect: Rect2) -> bool:
	return rect.position.x >= 6.0 and rect.position.y >= 6.0 and rect.end.x <= 634.0 and rect.end.y <= 354.0


func _press(action: StringName) -> void:
	var down := InputEventAction.new()
	down.action = action
	down.pressed = true
	get_root().push_input(down)
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	get_root().push_input(up)
	await process_frame
	await process_frame


func _press_echo_enter() -> void:
	var ev := InputEventKey.new()
	ev.keycode = KEY_ENTER
	ev.physical_keycode = KEY_ENTER
	ev.pressed = true
	ev.echo = true
	get_root().push_input(ev)
	await process_frame
	await process_frame


func _ui() -> Node:
	return current_scene.get_node_or_null("DialogueUI")


func _npc() -> Area2D:
	return current_scene.get_node_or_null("World/HarborFriend") as Area2D


func _player() -> CharacterBody2D:
	return current_scene.get_node_or_null("Player") as CharacterBody2D


func _backup_autosave(save: Node) -> void:
	var path := str(save.get("AUTOSAVE_PATH"))
	if FileAccess.file_exists(path):
		_autosave_backup = FileAccess.get_file_as_bytes(path)


func _restore_autosave(save: Node) -> void:
	var path := str(save.get("AUTOSAVE_PATH"))
	if _autosave_backup == null:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_buffer(_autosave_backup)


func _fail(msg: String) -> bool:
	push_error("smoke_verify_dialogue: " + msg)
	paused = false
	var save := get_root().get_node_or_null("SaveGame")
	if save != null:
		_restore_autosave(save)
	quit(1)
	return false
