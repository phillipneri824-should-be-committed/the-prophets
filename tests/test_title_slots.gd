extends RefCounted


func test_title_slot_panel_supports_create_cancel_delete_and_continue() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("title_slots_test")
	_remove_paths(paths)
	var scene := load("res://scenes/graybox/title.tscn") as PackedScene
	var title := scene.instantiate()
	Engine.get_main_loop().root.add_child(title)
	await Engine.get_main_loop().process_frame
	var failures: Array[String] = []

	title._open_slot_panel("new")
	title.slot_list.select(0)
	title.slot_list.item_selected.emit(0)
	title.name_edit.text = "Keyboard Run"
	title._create_named_slot()
	if SaveService.list_slots()[0].display_name != "Keyboard Run":
		failures.append("New Game did not create and name the selected slot")

	title._begin_delete()
	var before_cancel := FileAccess.get_file_as_string(paths["1"])
	title._cancel_confirmation()
	if FileAccess.get_file_as_string(paths["1"]) != before_cancel:
		failures.append("delete cancellation changed the slot")
	title._begin_delete()
	title._confirm_delete()
	if SaveService.list_slots()[0].status != "empty":
		failures.append("confirmed delete did not empty the selected slot")

	SaveService.create_slot(2, "Second", RunState.new_run_save(2, "Second"))
	title._open_slot_panel("continue")
	title.slot_list.select(1)
	title.slot_list.item_selected.emit(1)
	var continued: Dictionary = title._continue_selected_slot()
	await _wait_for_transition()
	if not continued.ok or RunState.selected_slot_id != 2:
		failures.append("Continue did not select and load the chosen slot")

	title.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}


func test_title_full_list_refuses_new_game_and_reports_action() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("title_full_test")
	_remove_paths(paths)
	for slot_id in range(1, 6):
		SaveService.create_slot(
			slot_id,
			"Slot %d" % slot_id,
			RunState.new_run_save(slot_id, "Slot %d" % slot_id),
		)
	var scene := load("res://scenes/graybox/title.tscn") as PackedScene
	var title := scene.instantiate()
	Engine.get_main_loop().root.add_child(title)
	await Engine.get_main_loop().process_frame
	title._open_slot_panel("new")
	var before := SaveService.list_slots().filter(func(entry): return entry.status != "empty").size()
	title._begin_create()
	var after := SaveService.list_slots().filter(func(entry): return entry.status != "empty").size()
	var error_visible: bool = title.error_label.visible
	title.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		before == 5 and after == 5 and error_visible,
		"full-list New Game must prompt reuse or deletion",
	)


func test_title_keyboard_create_name_cancel_confirm_delete_and_continue() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("title_keyboard_test")
	_remove_paths(paths)
	var scene := load("res://scenes/graybox/title.tscn") as PackedScene
	var title := scene.instantiate()
	Engine.get_main_loop().root.add_child(title)
	await Engine.get_main_loop().process_frame
	var failures: Array[String] = []

	title._open_slot_panel("new")
	await _inject_key(KEY_ENTER)
	title.name_edit.text = "Keyboard Slot"
	await _inject_key(KEY_ENTER)
	await _wait_for_transition()
	if SaveService.list_slots()[0].display_name != "Keyboard Slot":
		failures.append("keyboard name submission did not create the slot")

	TransitionService.request("town", GrayboxConfig.SAFE_SPAWNS["town"], false)
	await _wait_for_transition()
	var title_scene := load("res://scenes/graybox/title.tscn") as PackedScene
	var title_again := title_scene.instantiate()
	Engine.get_main_loop().root.add_child(title_again)
	await Engine.get_main_loop().process_frame
	title_again._open_slot_panel("continue")
	title_again._select_slot_item(1)
	title_again.delete_button.grab_focus()
	await _inject_key(KEY_SPACE)
	var before_cancel := FileAccess.get_file_as_string(paths["1"])
	await _inject_key(KEY_ESCAPE)
	if title_again.confirm_panel.visible:
		failures.append("Escape did not cancel delete confirmation")
	if FileAccess.get_file_as_string(paths["1"]) != before_cancel:
		failures.append("keyboard delete cancellation changed the slot")

	title_again.delete_button.grab_focus()
	await _inject_key(KEY_ENTER)
	await _inject_key(KEY_ENTER)
	if SaveService.list_slots()[0].status != "empty":
		failures.append("keyboard confirmation did not delete the selected slot")

	SaveService.create_slot(3, "Third", RunState.new_run_save(3, "Third"))
	title_again._open_slot_panel("continue")
	title_again._select_slot_item(3)
	title_again.slot_list.grab_focus()
	await _inject_key(KEY_ENTER)
	await _wait_for_transition()
	if RunState.selected_slot_id != 3:
		failures.append("keyboard Continue did not select the chosen slot")

	title.queue_free()
	title_again.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}


func test_delete_confirmation_retains_target_and_blocks_background_selection() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("title_delete_modal_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "One", RunState.new_run_save(1, "One"))
	SaveService.create_slot(2, "Two", RunState.new_run_save(2, "Two"))
	var scene := load("res://scenes/graybox/title.tscn") as PackedScene
	var title := scene.instantiate()
	Engine.get_main_loop().root.add_child(title)
	await Engine.get_main_loop().process_frame
	title._open_slot_panel("continue")
	title._select_slot_item(1)
	title._begin_delete()
	title.slot_list.select(1)
	title.slot_list.item_selected.emit(1)
	title._confirm_delete()
	await Engine.get_main_loop().process_frame
	var slots := SaveService.list_slots()
	var failures: Array[String] = []
	if slots[0].status != "empty":
		failures.append("confirmation deleted a retargeted slot instead of its original target")
	if slots[1].status != "valid":
		failures.append("background selection changed during modal confirmation")
	title.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return {"ok": failures.is_empty(), "message": "; ".join(failures)}


func test_rename_draft_cancels_when_selection_changes() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests("title_rename_target_test")
	_remove_paths(paths)
	SaveService.create_slot(1, "One", RunState.new_run_save(1, "One"))
	SaveService.create_slot(2, "Two", RunState.new_run_save(2, "Two"))
	var scene := load("res://scenes/graybox/title.tscn") as PackedScene
	var title := scene.instantiate()
	Engine.get_main_loop().root.add_child(title)
	await Engine.get_main_loop().process_frame
	title._open_slot_panel("continue")
	title._select_slot_item(1)
	title._begin_rename()
	title.name_edit.text = "Draft"
	title.slot_list.select(1)
	title.slot_list.item_selected.emit(1)
	var stale: Dictionary = title._rename_selected_slot()
	var slots := SaveService.list_slots()
	title.queue_free()
	await Engine.get_main_loop().process_frame
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		not stale.ok
		and slots[0].display_name == "One"
		and slots[1].display_name == "Two",
		"changing selection must cancel a stale rename draft",
	)


func _wait_for_transition() -> void:
	for _frame in range(20):
		await Engine.get_main_loop().process_frame
		if not TransitionService.is_transitioning():
			return


func _remove_paths(paths: Dictionary) -> void:
	for key in paths:
		var path: String = str(paths[key])
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	if paths.has("directory"):
		DirAccess.remove_absolute(str(paths["directory"]))


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message if not condition else ""}


func _inject_key(keycode: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	Input.parse_input_event(event)
	await Engine.get_main_loop().process_frame
	var released := InputEventKey.new()
	released.keycode = keycode
	released.pressed = false
	Input.parse_input_event(released)
	await Engine.get_main_loop().process_frame
