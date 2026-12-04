extends CanvasLayer

@onready var _message: Label = %Message

var _menu_open := false


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS


func _find_hub_odd_job() -> Node:
	var scene := get_tree().current_scene
	if scene != null:
		return scene.get_node_or_null("HubOddJob")
	return null


func _abandon_active_hub_odd_job() -> void:
	var job := _find_hub_odd_job()
	if job != null and job.has_method("abandon_if_active"):
		job.abandon_if_active()


func _find_dialogue_ui() -> Node:
	var scene := get_tree().current_scene
	if scene != null:
		var on_scene := scene.get_node_or_null("DialogueUI")
		if on_scene != null:
			return on_scene
	for child in get_tree().root.get_children():
		var nested := child.get_node_or_null("DialogueUI")
		if nested != null:
			return nested
	return null


func _find_hub_upgrade() -> Node:
	var scene := get_tree().current_scene
	if scene != null:
		var on_scene := scene.get_node_or_null("HubUpgrade")
		if on_scene != null:
			return on_scene
	for child in get_tree().root.get_children():
		var nested := child.get_node_or_null("HubUpgrade")
		if nested != null:
			return nested
	return null


func _find_map_view() -> Node:
	var scene := get_tree().current_scene
	if scene != null:
		return scene.get_node_or_null("WholeMapView")
	return null


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		# Esc closes the whole-map view (story 5.3) rather than opening the menu over it.
		var map_view := _find_map_view()
		if map_view != null and map_view.has_method("is_open") and bool(map_view.call("is_open")):
			map_view.call("close_map")
			get_viewport().set_input_as_handled()
			return
		var dialogue := _find_dialogue_ui()
		if dialogue != null and dialogue.has_method("is_open") and dialogue.is_open():
			if dialogue.has_method("close_dialogue"):
				dialogue.close_dialogue()
			get_viewport().set_input_as_handled()
			return
		var upgrade := _find_hub_upgrade()
		if upgrade != null and upgrade.has_method("is_open") and bool(upgrade.call("is_open")):
			if upgrade.has_method("close_panel"):
				upgrade.call("close_panel")
			get_viewport().set_input_as_handled()
			return
		if _menu_open:
			_close_menu()
		else:
			_open_menu()
		get_viewport().set_input_as_handled()


func _open_menu() -> void:
	_menu_open = true
	visible = true
	get_tree().paused = true
	_clear_message()
	_refresh_slot_labels()


func _close_menu() -> void:
	_menu_open = false
	visible = false
	get_tree().paused = false


func _get_player() -> CharacterBody2D:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	return scene.get_node_or_null("Player") as CharacterBody2D


func _set_message(text: String) -> void:
	_message.text = text


func _clear_message() -> void:
	_message.text = ""


func _refresh_slot_labels() -> void:
	for i in SaveGame.MAX_SLOTS:
		var label: Label = get_node_or_null("MenuPanel/Margin/VBox/SlotRow%d/SlotLabel" % i) as Label
		if label == null:
			continue
		# A save with a started story names its prophet and chapter ("Jonah · The call", story 6.1).
		var name_part := SaveGame.slot_campaign_label(i)
		if name_part.is_empty():
			name_part = SaveGame.slot_display_name(i)
		if name_part.is_empty():
			label.text = "Slot %d" % (i + 1)
		else:
			label.text = "Slot %d (%s)" % [i + 1, name_part]


func _on_resume_pressed() -> void:
	_close_menu()


func _on_continue_pressed() -> void:
	var player := _get_player()
	if player == null:
		_set_message("No player found.")
		return
	var err: String = await SaveGame.continue_from_autosave(player)
	# Cross-scene restore frees this menu with the old scene.
	if not is_instance_valid(self):
		return
	if err != "":
		_set_message(err)
	else:
		_abandon_active_hub_odd_job()
		_set_message("Continued from auto-save.")
		_refresh_slot_labels()




func _on_save_slot_pressed(index: int) -> void:
	var player := _get_player()
	if player == null:
		_set_message("No player found.")
		return
	var display := "Slot %d" % (index + 1)
	if SaveGame.save_to_slot(index, display, player):
		_set_message("Saved to %s." % display)
		_refresh_slot_labels()
	else:
		_set_message("Save failed for slot %d." % (index + 1))


func _on_load_slot_pressed(index: int) -> void:
	var player := _get_player()
	if player == null:
		_set_message("No player found.")
		return
	var err: String = await SaveGame.load_from_slot(index, player)
	if not is_instance_valid(self):
		return
	if err != "":
		_set_message(err)
	else:
		_abandon_active_hub_odd_job()
		_set_message("Loaded slot %d." % (index + 1))
		_refresh_slot_labels()




func _on_save_slot_0_pressed() -> void:
	_on_save_slot_pressed(0)


func _on_save_slot_1_pressed() -> void:
	_on_save_slot_pressed(1)


func _on_save_slot_2_pressed() -> void:
	_on_save_slot_pressed(2)


func _on_save_slot_3_pressed() -> void:
	_on_save_slot_pressed(3)


func _on_save_slot_4_pressed() -> void:
	_on_save_slot_pressed(4)


func _on_load_slot_0_pressed() -> void:
	_on_load_slot_pressed(0)


func _on_load_slot_1_pressed() -> void:
	_on_load_slot_pressed(1)


func _on_load_slot_2_pressed() -> void:
	_on_load_slot_pressed(2)


func _on_load_slot_3_pressed() -> void:
	_on_load_slot_pressed(3)


func _on_load_slot_4_pressed() -> void:
	_on_load_slot_pressed(4)