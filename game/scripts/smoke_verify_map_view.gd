extends SceneTree

## Headless smoke for the whole-map view (story 5.3):
## - the map key opens it on the overworld: you-are-here, every registry site named, active gate
## - the map key or Esc closes it straight back to walking; Esc never opens the pause menu over it
## - it does nothing in towns, adventures, dialogue or the pause menu
## - it follows guidance (active gate, charge) and never writes a save
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_map_view.gd

const DialogueTreeLoader = preload("res://scripts/dialogue_tree_loader.gd")
const OVERWORLD := "res://scenes/overworld.tscn"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	var save := get_root().get_node_or_null("SaveGame")
	if save == null:
		return _fail("SaveGame autoload missing")
	_clear_autosave(save)
	if not InputMap.has_action("map"):
		return _fail("project has no 'map' input action")

	if not await _mount(OVERWORLD):
		return
	if not await _check_open_close(save):
		return
	if not await _check_esc():
		return
	if not await _check_blocked_on_overworld():
		return
	if not await _check_guidance(save):
		return
	if not await _check_elsewhere():
		return

	_clear_autosave(save)
	print("smoke_verify_map_view: OK (opens and closes, you-are-here + labels + gate, blocked in towns/dialogue/pause, no saves)")
	quit(0)


func _check_open_close(save: Node) -> bool:
	var view := _view()
	if view == null:
		return _fail("overworld has no WholeMapView")
	if bool(view.call("is_open")) or (view as CanvasLayer).visible:
		return _fail("map view should start closed")
	var before := FileAccess.get_file_as_string(str(save.get("AUTOSAVE_PATH")))
	var player := _player()

	await _press(&"map")
	if not bool(view.call("is_open")) or not (view as CanvasLayer).visible or not paused:
		return _fail("map key should open the view and hold the game still")
	var here: Vector2 = view.call("you_are_here_point")
	if here.distance_to(view.call("map_point", player.global_position)) > 0.5:
		return _fail("you-are-here should sit at the player's spot")
	var bounds: Rect2 = view.call("map_rect")
	if not bounds.has_point(here):
		return _fail("you-are-here is off the map")
	var gate: Vector2 = view.call("gate_point")
	if gate.distance_to(view.call("map_point", WorldMap.site_position("gath_hepher"))) > 0.5:
		return _fail("active gate ring should sit on Gath-hepher")
	var boxes: Array[Rect2] = []
	for id in SiteRegistry.ids():
		var sid := str(id)
		var label := view.call("site_label", sid) as Label
		if label == null or label.text != SiteRegistry.display_name(sid):
			return _fail("site %s should be named on the map" % sid)
		var box := Rect2(label.position + Vector2(0, 2), label.size - Vector2(0, 3))
		if not bounds.encloses(box):
			return _fail("label %s runs off the map" % sid)
		for other in boxes:
			if box.intersects(other):
				return _fail("label %s overlaps another label" % sid)
		boxes.append(box)
	if int(view.call("placement_misses")) != 0:
		return _fail("%d site labels found no free spot" % int(view.call("placement_misses")))

	# The player stands still while the map is open.
	var held := player.global_position
	Input.action_press("move_right")
	for _i in 10:
		await physics_frame
	Input.action_release("move_right")
	if player.global_position.distance_to(held) > 0.5:
		return _fail("player should not move while the map is open")

	await _press(&"map")
	if bool(view.call("is_open")) or (view as CanvasLayer).visible or paused:
		return _fail("map key again should close the view and unpause")
	Input.action_press("move_right")
	for _i in 12:
		await physics_frame
	Input.action_release("move_right")
	if player.global_position.x <= held.x + 4.0:
		return _fail("player should walk again after closing the map")

	if FileAccess.get_file_as_string(str(save.get("AUTOSAVE_PATH"))) != before:
		return _fail("opening and closing the map must not write a save")
	return true


func _check_esc() -> bool:
	var view := _view()
	var menu := current_scene.get_node_or_null("PauseMenu") as CanvasLayer
	await _press(&"map")
	await _press(&"pause")
	if bool(view.call("is_open")) or paused:
		return _fail("Esc should close the map view")
	if menu == null or menu.visible:
		return _fail("Esc on the map must not open the pause menu")
	return true


func _check_blocked_on_overworld() -> bool:
	var view := _view()
	var menu := current_scene.get_node("PauseMenu") as CanvasLayer
	# Pause menu open: the map key does nothing and the menu stays.
	await _press(&"pause")
	if not menu.visible:
		return _fail("Esc should open the pause menu")
	await _press(&"map")
	if bool(view.call("is_open")) or not menu.visible or not paused:
		return _fail("map key must do nothing while paused")
	await _press(&"pause")
	if menu.visible or paused:
		return _fail("pause menu should close again")

	# Dialogue open: the map key does nothing.
	var ui := (load("res://scenes/dialogue_ui.tscn") as PackedScene).instantiate()
	ui.name = "DialogueUI"
	current_scene.add_child(ui)
	await process_frame
	ui.call("open_dialogue", DialogueTreeLoader.load_json("res://data/harbor_friend_dialogue.json"), "Harbor Friend")
	await process_frame
	if not bool(ui.call("is_open")):
		return _fail("test dialogue did not open")
	await _press(&"map")
	if bool(view.call("is_open")):
		return _fail("map key must do nothing during a dialogue")
	ui.call("close_dialogue")
	await process_frame
	ui.queue_free()
	await process_frame
	if paused:
		return _fail("tree should be unpaused after the dialogue test")
	return true


func _check_guidance(save: Node) -> bool:
	var view := _view()
	save.call("set_active_gate", "joppa")
	save.call("set_charge", "Find the ship at Joppa.")
	await _press(&"map")
	var ok := true
	var gate: Vector2 = view.call("gate_point")
	if gate.distance_to(view.call("map_point", WorldMap.site_position("joppa"))) > 0.5:
		ok = _fail("gate ring should follow guidance to Joppa")
	elif not _has_text(view, "Go to Joppa") or not _has_text(view, "Find the ship at Joppa."):
		ok = _fail("legend should show the active gate and the charge separately")
	view.call("close_map")
	save.call("set_active_gate", "")
	save.call("set_charge", "")
	return ok


func _check_elsewhere() -> bool:
	for path in ["res://scenes/town_joppa.tscn", "res://scenes/town_jerusalem.tscn", "res://scenes/adventure_stub.tscn"]:
		if not await _mount(path):
			return false
		if current_scene.get_node_or_null("WholeMapView") != null:
			return _fail("%s should have no map view" % path)
		await _press(&"map")
		if paused:
			return _fail("map key in %s should do nothing" % path)
		var menu := current_scene.get_node_or_null("PauseMenu") as CanvasLayer
		if menu != null and menu.visible:
			return _fail("map key in %s must not touch the pause menu" % path)
	return true


func _has_text(node: Node, text: String) -> bool:
	if node is Label and (node as Label).text == text and (node as Label).visible:
		return true
	for child in node.get_children():
		if _has_text(child, text):
			return true
	return false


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


func _mount(path: String) -> bool:
	if change_scene_to_file(path) != OK:
		return _fail("could not load %s" % path)
	await process_frame
	await process_frame
	await physics_frame
	if current_scene == null or current_scene.scene_file_path != path or _player() == null:
		return _fail("%s did not mount" % path)
	return true


func _view() -> Node:
	return current_scene.get_node_or_null("WholeMapView")


func _player() -> CharacterBody2D:
	return current_scene.get_node_or_null("Player") as CharacterBody2D


func _clear_autosave(save: Node) -> void:
	var path := str(save.get("AUTOSAVE_PATH"))
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _fail(msg: String) -> bool:
	push_error("smoke_verify_map_view: " + msg)
	paused = false
	quit(1)
	return false
