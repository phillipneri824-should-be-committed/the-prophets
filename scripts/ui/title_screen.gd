extends Control

@onready var new_button: Button = %NewButton
@onready var continue_button: Button = %ContinueButton
@onready var error_label: Label = %ErrorLabel
@onready var save_label: Label = %SaveLabel
@onready var main_menu: Control = %MainMenu
@onready var slot_panel: Control = %SlotPanel
@onready var slot_list: ItemList = %SlotList
@onready var slot_heading: Label = %SlotHeading
@onready var slot_help: Label = %SlotHelp
@onready var name_edit: LineEdit = %NameEdit
@onready var name_row: Control = %NameRow
@onready var create_button: Button = %CreateButton
@onready var select_button: Button = %SelectButton
@onready var rename_button: Button = %RenameButton
@onready var delete_button: Button = %DeleteButton
@onready var back_button: Button = %BackButton
@onready var confirm_panel: Control = %ConfirmPanel
@onready var confirm_label: Label = %ConfirmLabel
@onready var confirm_button: Button = %ConfirmButton
@onready var cancel_button: Button = %ConfirmCancelButton

var _panel_mode: String = ""
var _selected_slot_id: int = 0
var _name_action: String = "create"
var _rename_slot_id: int = 0
var _confirmation_slot_id: int = 0


func _ready() -> void:
	new_button.pressed.connect(_start_new)
	continue_button.pressed.connect(_continue)
	create_button.pressed.connect(_begin_create)
	select_button.pressed.connect(_continue_selected_slot)
	rename_button.pressed.connect(_begin_rename)
	delete_button.pressed.connect(_begin_delete)
	back_button.pressed.connect(_cancel_slot_panel)
	confirm_button.pressed.connect(_confirm_delete)
	cancel_button.pressed.connect(_cancel_confirmation)
	slot_list.item_selected.connect(_slot_selected)
	name_edit.text_submitted.connect(_name_submitted)
	SaveService.error_reported.connect(_show_error)
	SaveService.slots_changed.connect(_refresh_main)
	_refresh_main()
	new_button.grab_focus()


func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if key_event.keycode == KEY_ESCAPE:
		if confirm_panel.visible:
			_cancel_confirmation()
		elif slot_panel.visible:
			_cancel_slot_panel()
		get_viewport().set_input_as_handled()
		return
	if confirm_panel.visible:
		if key_event.keycode in [KEY_TAB, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
			_move_buttons([confirm_button, cancel_button], 1)
			get_viewport().set_input_as_handled()
		elif key_event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_activate_focused_control()
			get_viewport().set_input_as_handled()
		else:
			get_viewport().set_input_as_handled()
		return
	var focused := get_viewport().gui_get_focus_owner()
	if focused == name_edit:
		if key_event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
			_name_submitted(name_edit.text)
			get_viewport().set_input_as_handled()
		return
	match key_event.keycode:
		KEY_UP, KEY_LEFT:
			_move_keyboard_focus(-1)
			get_viewport().set_input_as_handled()
		KEY_DOWN, KEY_RIGHT:
			_move_keyboard_focus(1)
			get_viewport().set_input_as_handled()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_activate_focused_control()
			get_viewport().set_input_as_handled()


func _refresh_main() -> void:
	var slots := SaveService.list_slots()
	var occupied := 0
	var valid := 0
	for entry in slots:
		if entry.status != "empty":
			occupied += 1
		if entry.status == "valid":
			valid += 1
	continue_button.disabled = valid == 0
	save_label.text = "%d / %d named slots used; %d continuable" % [
		occupied,
		SaveSchema.SLOT_COUNT,
		valid,
	]
	if slot_panel.visible:
		_refresh_slot_panel()


func _start_new() -> void:
	_open_slot_panel("new")


func _continue() -> void:
	_open_slot_panel("continue")


func _open_slot_panel(mode: String) -> void:
	_panel_mode = mode
	_selected_slot_id = 0
	_name_action = "create"
	_rename_slot_id = 0
	_confirmation_slot_id = 0
	error_label.visible = false
	main_menu.visible = false
	slot_panel.visible = true
	confirm_panel.visible = false
	slot_heading.text = "NEW GAME — CHOOSE AN EMPTY SLOT" if mode == "new" else "CONTINUE — CHOOSE A SLOT"
	_refresh_slot_panel()
	var entries := SaveService.list_slots()
	var preferred := (
		SaveService.first_available_slot_id()
		if mode == "new"
		else _first_valid_slot_id(entries)
	)
	if preferred == 0 and mode == "new":
		_show_error("All five slots are in use. Select an existing slot or delete one.")
		preferred = 1
	if preferred > 0:
		_select_slot_item(preferred)
	slot_list.grab_focus()


func _refresh_slot_panel() -> void:
	slot_list.clear()
	var entries := SaveService.list_slots()
	for entry in entries:
		var text := "SLOT %d  —  EMPTY" % int(entry.slot_id)
		if entry.status == "valid":
			text = "SLOT %d  —  %s  (%s)" % [
				int(entry.slot_id),
				str(entry.display_name),
				str(entry.saved_scene).to_upper(),
			]
		elif entry.status == "unavailable":
			text = "SLOT %d  —  UNAVAILABLE  (%s)" % [
				int(entry.slot_id),
				str(entry.error),
			]
		var index := slot_list.add_item(text)
		slot_list.set_item_metadata(index, entry)
		if entry.status == "unavailable":
			slot_list.set_item_icon_modulate(index, Color(1.0, 0.7, 0.55))
	_update_action_visibility()


func _slot_selected(index: int) -> void:
	if confirm_panel.visible:
		return
	if index < 0 or index >= slot_list.item_count:
		return
	var entry: Dictionary = slot_list.get_item_metadata(index)
	var next_slot_id := int(entry.slot_id)
	if _name_action == "rename" and next_slot_id != _rename_slot_id:
		_name_action = "create"
		_rename_slot_id = 0
		name_row.visible = false
	_selected_slot_id = int(entry.slot_id)
	_update_action_visibility()


func _select_slot_item(slot_id: int) -> void:
	for index in range(slot_list.item_count):
		var entry: Dictionary = slot_list.get_item_metadata(index)
		if int(entry.slot_id) == slot_id:
			slot_list.select(index)
			_slot_selected(index)
			return


func _update_action_visibility() -> void:
	var entry := _selected_entry()
	var occupied: bool = not entry.is_empty() and str(entry.status) != "empty"
	var valid: bool = not entry.is_empty() and str(entry.status) == "valid"
	var empty: bool = not entry.is_empty() and str(entry.status) == "empty"
	create_button.visible = _panel_mode == "new"
	create_button.disabled = SaveService.first_available_slot_id() == 0 or not empty
	select_button.visible = _panel_mode == "continue"
	select_button.disabled = not valid
	rename_button.visible = valid
	delete_button.visible = occupied
	name_row.visible = (
		_panel_mode == "new"
		and (empty or _name_action == "rename")
	)
	slot_help.text = (
		"Arrows choose. Enter/Space activates. Tab reaches actions. Escape cancels."
	)
	if _panel_mode == "new" and SaveService.first_available_slot_id() == 0:
		slot_help.text += " Delete a slot before creating another."


func _begin_create() -> void:
	if SaveService.first_available_slot_id() == 0:
		_show_error("All five slots are in use. Select an existing slot or delete one.")
		return
	var entry := _selected_entry()
	if entry.is_empty() or entry.status != "empty":
		_select_slot_item(SaveService.first_available_slot_id())
		entry = _selected_entry()
	_name_action = "create"
	name_row.visible = true
	name_edit.text = ""
	name_edit.placeholder_text = "Enter a name (1-%d characters)" % SaveSchema.MAX_DISPLAY_NAME_LENGTH
	name_edit.grab_focus()


func _create_named_slot() -> Dictionary:
	var entry := _selected_entry()
	if entry.is_empty() or entry.status != "empty":
		return _operation_error("Choose an empty slot before creating a new game.")
	var result := SaveService.create_slot(
		_selected_slot_id,
		name_edit.text,
		RunState.new_run_save(_selected_slot_id, name_edit.text),
	)
	if not result.ok:
		_show_error(result.error)
		name_edit.grab_focus()
		return result
	RunState.reset_new_run(_selected_slot_id, name_edit.text.strip_edges())
	TransitionService.request("town", GrayboxConfig.SAFE_SPAWNS["town"], true)
	return result


func _continue_selected_slot() -> Dictionary:
	var result := SaveService.continue_slot(_selected_slot_id)
	if not result.ok:
		_show_error(result.error)
	return result


func _begin_rename() -> void:
	var entry := _selected_entry()
	if entry.is_empty() or entry.status != "valid":
		_show_error("Only a readable occupied slot can be renamed.")
		return
	_name_action = "rename"
	_rename_slot_id = _selected_slot_id
	name_edit.text = str(entry.display_name)
	name_row.visible = true
	name_edit.select_all()
	name_edit.grab_focus()


func _rename_selected_slot() -> Dictionary:
	if _rename_slot_id != _selected_slot_id:
		return _operation_error("Choose the renamed slot again before submitting its name.")
	var result := SaveService.rename_slot(_selected_slot_id, name_edit.text)
	if not result.ok:
		_show_error(result.error)
		name_edit.grab_focus()
		return result
	_name_action = "create"
	_rename_slot_id = 0
	_refresh_slot_panel()
	_select_slot_item(_selected_slot_id)
	_show_error("")
	return result


func _name_submitted(_text: String) -> void:
	if _name_action == "rename":
		_rename_selected_slot()
	else:
		_create_named_slot()


func _begin_delete() -> void:
	var entry := _selected_entry()
	if entry.is_empty() or entry.status == "empty":
		_show_error("Choose an occupied slot to delete.")
		return
	confirm_label.text = (
		"DELETE SLOT %d?\n%s\nThis cannot be undone."
		% [_selected_slot_id, str(entry.display_name)]
	)
	_confirmation_slot_id = _selected_slot_id
	confirm_panel.visible = true
	_set_underlying_slot_controls_enabled(false)
	confirm_button.grab_focus()


func _confirm_delete() -> Dictionary:
	var slot_id := _confirmation_slot_id
	var result := SaveService.delete_slot(slot_id)
	if not result.ok:
		_show_error(result.error)
		return result
	confirm_panel.visible = false
	_confirmation_slot_id = 0
	_set_underlying_slot_controls_enabled(true)
	_refresh_slot_panel()
	var next_slot_id := slot_id + 1 if slot_id < SaveSchema.SLOT_COUNT else 1
	_select_slot_item(next_slot_id)
	slot_list.grab_focus()
	return result


func _cancel_confirmation() -> void:
	confirm_panel.visible = false
	_confirmation_slot_id = 0
	_set_underlying_slot_controls_enabled(true)
	delete_button.grab_focus()


func _cancel_slot_panel() -> void:
	confirm_panel.visible = false
	_confirmation_slot_id = 0
	slot_panel.visible = false
	main_menu.visible = true
	_panel_mode = ""
	_selected_slot_id = 0
	_refresh_main()
	new_button.grab_focus()


func _show_error(message: String) -> void:
	error_label.text = message
	error_label.visible = not message.is_empty()


func _operation_error(message: String) -> Dictionary:
	_show_error(message)
	return {"ok": false, "error": message}


func _selected_entry() -> Dictionary:
	for index in range(slot_list.item_count):
		var entry: Dictionary = slot_list.get_item_metadata(index)
		if int(entry.slot_id) == _selected_slot_id:
			return entry
	return {}


func _first_valid_slot_id(entries: Array[Dictionary]) -> int:
	for entry in entries:
		if entry.status == "valid":
			return int(entry.slot_id)
	return 0


func _move_keyboard_focus(direction: int) -> void:
	if slot_panel.visible:
		if confirm_panel.visible:
			_move_buttons([confirm_button, cancel_button], direction)
		elif get_viewport().gui_get_focus_owner() == slot_list:
			var current := slot_list.get_selected_items()
			var selected := current[0] if not current.is_empty() else 0
			var next := wrapi(selected + direction, 0, slot_list.item_count)
			slot_list.select(next)
			_slot_selected(next)
		return
	var buttons := _enabled_menu_buttons()
	if buttons.is_empty():
		return
	var current := buttons.find(get_viewport().gui_get_focus_owner())
	var next := wrapi((0 if current == -1 else current) + direction, 0, buttons.size())
	buttons[next].grab_focus()


func _move_buttons(buttons: Array[Button], direction: int) -> void:
	var current := buttons.find(get_viewport().gui_get_focus_owner())
	buttons[wrapi((0 if current == -1 else current) + direction, 0, buttons.size())].grab_focus()


func _activate_focused_control() -> void:
	var focused := get_viewport().gui_get_focus_owner()
	if focused is Button and not (focused as Button).disabled:
		(focused as Button).pressed.emit()
	elif focused == name_edit:
		_name_submitted(name_edit.text)
	elif focused == slot_list:
		var entry := _selected_entry()
		if _panel_mode == "continue" and entry.status == "valid":
			_continue_selected_slot()
		elif _panel_mode == "new" and entry.status == "empty":
			_begin_create()
		elif entry.status != "empty":
			_begin_delete()


func _set_underlying_slot_controls_enabled(value: bool) -> void:
	slot_list.focus_mode = Control.FOCUS_ALL if value else Control.FOCUS_NONE
	slot_list.mouse_filter = Control.MOUSE_FILTER_STOP if value else Control.MOUSE_FILTER_IGNORE
	for control in [
		create_button,
		select_button,
		rename_button,
		delete_button,
		back_button,
		name_edit,
	]:
		control.focus_mode = Control.FOCUS_ALL if value else Control.FOCUS_NONE
		control.mouse_filter = Control.MOUSE_FILTER_STOP if value else Control.MOUSE_FILTER_IGNORE
	if value:
		_update_action_visibility()


func _enabled_menu_buttons() -> Array[Button]:
	var buttons: Array[Button] = []
	for button in [new_button, continue_button]:
		if not button.disabled:
			buttons.append(button)
	return buttons
