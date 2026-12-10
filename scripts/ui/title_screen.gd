extends Control

const CampaignRegistry = preload("res://scripts/data/campaign_registry.gd")
const UiTheme = preload("res://scripts/ui/ui_theme.gd")

@onready var new_button: Button = %NewButton
@onready var continue_button: Button = %ContinueButton
@onready var error_label: Label = %ErrorLabel
@onready var save_label: Label = %SaveLabel
@onready var main_menu: Control = %MainMenu
@onready var campaign_panel: Control = %CampaignPanel
@onready var campaign_list: ItemList = %CampaignList
@onready var campaign_heading: Label = %CampaignHeading
@onready var campaign_help: Label = %CampaignHelp
@onready var campaign_choose_button: Button = %CampaignChooseButton
@onready var campaign_cancel_button: Button = %CampaignCancelButton
@onready var slot_panel: Control = %SlotPanel
@onready var slot_list: ItemList = %SlotList
@onready var slot_heading: Label = %SlotHeading
@onready var slot_help: Label = %SlotHelp
@onready var name_edit: LineEdit = %NameEdit
@onready var name_prompt: Label = $SlotPanel/NameRow/NamePrompt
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
@onready var unsafe_prompt = %UnsafeStatePrompt

var _panel_mode: String = ""
var _selected_slot_id: int = 0
var _name_action: String = "create"
var _rename_slot_id: int = 0
var _confirmation_slot_id: int = 0
var _selected_campaign_id: String = ""
var _slot_from_campaign_selector: bool = false


func _ready() -> void:
	get_tree().paused = false
	get_viewport().canvas_transform = Transform2D.IDENTITY
	main_menu.visible = true
	campaign_panel.visible = false
	slot_panel.visible = false
	confirm_panel.visible = false
	new_button.pressed.connect(_start_new)
	continue_button.pressed.connect(_continue)
	campaign_choose_button.pressed.connect(_confirm_campaign)
	campaign_cancel_button.pressed.connect(_cancel_campaign_panel)
	create_button.pressed.connect(_begin_create)
	select_button.pressed.connect(_continue_selected_slot)
	rename_button.pressed.connect(_begin_rename)
	delete_button.pressed.connect(_begin_delete)
	back_button.pressed.connect(_cancel_slot_panel)
	confirm_button.pressed.connect(_confirm_delete)
	cancel_button.pressed.connect(_cancel_confirmation)
	slot_list.item_selected.connect(_slot_selected)
	campaign_list.item_selected.connect(_campaign_selected)
	name_edit.text_submitted.connect(_name_submitted)
	unsafe_prompt.decision_confirmed.connect(_resolve_full_slot_prompt)
	unsafe_prompt.decision_cancelled.connect(_cancel_full_slot_prompt)
	SaveService.error_reported.connect(_show_error)
	SaveService.slots_changed.connect(_refresh_main)
	_style_screen()
	_refresh_main()
	new_button.grab_focus()


## The storybook skin from the prototype's title screen (UX spec 3.4): a dimmed tile backdrop
## (in the scene), outlined heading and tagline, paper cards behind every menu, ink text and
## the cyan focus border on buttons and rows. Layout and node names stay in title.tscn.
func _style_screen() -> void:
	UiTheme.style_outlined($MainMenu/Heading, UiTheme.SIZE_TITLE, UiTheme.PAPER, UiTheme.OUTLINE_TITLE)
	UiTheme.style_outlined($MainMenu/Tagline, UiTheme.SIZE_TAGLINE, UiTheme.GOLD_GLOW, UiTheme.OUTLINE_WORLD)
	UiTheme.style_outlined($Controls, UiTheme.SIZE_WORLD, UiTheme.PAPER, UiTheme.OUTLINE_WORLD)
	UiTheme.style_outlined(error_label, UiTheme.SIZE_BODY, UiTheme.PAPER, UiTheme.OUTLINE_WORLD)
	UiTheme.style_outlined(campaign_heading, UiTheme.SIZE_HEADING, UiTheme.PAPER, UiTheme.OUTLINE_HEADING)
	UiTheme.style_outlined(slot_heading, UiTheme.SIZE_HEADING, UiTheme.PAPER, UiTheme.OUTLINE_HEADING)
	UiTheme.style_text(save_label, UiTheme.SIZE_WORLD, UiTheme.INK)
	UiTheme.style_text(campaign_help, UiTheme.SIZE_WORLD, UiTheme.INK)
	UiTheme.style_text(slot_help, UiTheme.SIZE_WORLD, UiTheme.INK)
	UiTheme.style_text(confirm_label, UiTheme.SIZE_BODY, UiTheme.INK)
	UiTheme.style_text(name_prompt, UiTheme.SIZE_BODY, UiTheme.INK)
	for card in [$MainMenu/MenuCard, $CampaignPanel/CampaignCard, $SlotPanel/SlotCard, confirm_panel]:
		UiTheme.style_panel(card)
	UiTheme.style_list(campaign_list)
	UiTheme.style_list(slot_list)
	UiTheme.style_field(name_edit)
	for button in [
		new_button,
		continue_button,
		campaign_choose_button,
		campaign_cancel_button,
		create_button,
		select_button,
		rename_button,
		delete_button,
		back_button,
		confirm_button,
		cancel_button,
	]:
		UiTheme.style_button(button)


func _input(event: InputEvent) -> void:
	if unsafe_prompt.visible:
		return
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if key_event.keycode == KEY_ESCAPE:
		if confirm_panel.visible:
			_cancel_confirmation()
		elif campaign_panel.visible:
			_cancel_campaign_panel()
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
	if campaign_panel.visible and focused == campaign_list:
		match key_event.keycode:
			KEY_UP, KEY_LEFT:
				_move_campaign_focus(-1)
				get_viewport().set_input_as_handled()
				return
			KEY_DOWN, KEY_RIGHT:
				_move_campaign_focus(1)
				get_viewport().set_input_as_handled()
				return
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_confirm_campaign()
				get_viewport().set_input_as_handled()
				return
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
	_open_campaign_panel()


func _continue() -> void:
	_open_slot_panel("continue")


func _open_campaign_panel() -> void:
	_selected_campaign_id = ""
	_slot_from_campaign_selector = false
	_panel_mode = ""
	error_label.visible = false
	main_menu.visible = false
	slot_panel.visible = false
	confirm_panel.visible = false
	campaign_panel.visible = true
	campaign_heading.text = "NEW GAME — CHOOSE A CAMPAIGN"
	_refresh_campaign_panel()
	if campaign_list.item_count > 0:
		_select_campaign_item(0)
		campaign_list.grab_focus()


func _refresh_campaign_panel() -> void:
	campaign_list.clear()
	for campaign in CampaignRegistry.all_campaigns():
		var text := "AVAILABLE  —  %s" % str(campaign.display_name)
		if not bool(campaign.available):
			text = "UNAVAILABLE  —  %s  —  %s" % [
				str(campaign.display_name),
				str(campaign.unavailable_reason),
			]
		var index := campaign_list.add_item(text)
		campaign_list.set_item_metadata(index, campaign)
		if not bool(campaign.available):
			campaign_list.set_item_icon_modulate(index, Color(0.65, 0.65, 0.7))
	_update_campaign_actions()


func _campaign_selected(index: int) -> void:
	if index < 0 or index >= campaign_list.item_count:
		return
	var campaign: Dictionary = campaign_list.get_item_metadata(index)
	_selected_campaign_id = str(campaign.id)
	_update_campaign_actions()


func _select_campaign_item(index: int) -> void:
	if index < 0 or index >= campaign_list.item_count:
		return
	campaign_list.select(index)
	_campaign_selected(index)


func _confirm_campaign() -> Dictionary:
	if _selected_campaign_id.is_empty():
		var selected := campaign_list.get_selected_items()
		if not selected.is_empty():
			_campaign_selected(selected[0])
	var campaign := CampaignRegistry.get_campaign(_selected_campaign_id)
	if campaign.is_empty() or not bool(campaign.available):
		var reason := (
			str(campaign.unavailable_reason)
			if not campaign.is_empty()
			else "Choose a campaign first."
		)
		_show_error(reason)
		return {"ok": false, "error": reason}
	_slot_from_campaign_selector = true
	campaign_panel.visible = false
	_open_slot_panel("new")
	return {"ok": true, "error": ""}


func _cancel_campaign_panel() -> void:
	campaign_panel.visible = false
	slot_panel.visible = false
	main_menu.visible = true
	_selected_campaign_id = ""
	_panel_mode = ""
	_slot_from_campaign_selector = false
	_refresh_main()
	new_button.grab_focus()


func _open_slot_panel(mode: String) -> void:
	_panel_mode = mode
	_selected_slot_id = 0
	_name_action = "create"
	_rename_slot_id = 0
	_confirmation_slot_id = 0
	error_label.visible = false
	main_menu.visible = false
	campaign_panel.visible = false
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
		_show_full_slots_prompt()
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
			text = "SLOT %d  —  %s  [%s • %s%s]" % [
				int(entry.slot_id),
				str(entry.display_name),
				str(entry.campaign_display_name),
				str(entry.saved_scene).to_upper(),
				" • COMPLETED" if bool(entry.campaign_completed) else "",
			]
		elif entry.status == "unavailable":
			text = "SLOT %d  —  %s  [%s]  —  %s" % [
				int(entry.slot_id),
				str(entry.display_name),
				str(entry.campaign_display_name),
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
	if _panel_mode == "new":
		slot_help.text = (
			"%s selected. " % CampaignRegistry.display_name(_selected_campaign_id)
			+ slot_help.text
		)
	if _panel_mode == "new" and SaveService.first_available_slot_id() == 0:
		slot_help.text += " Delete a slot before creating another."


func _begin_create() -> void:
	if SaveService.first_available_slot_id() == 0:
		_show_full_slots_prompt()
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
	var campaign_id := _selected_campaign_id
	if campaign_id.is_empty():
		campaign_id = CampaignRegistry.DEFAULT_CAMPAIGN_ID
		_selected_campaign_id = campaign_id
	if not CampaignRegistry.is_available(campaign_id):
		return _operation_error("Choose an available campaign before creating a slot.")
	var result := SaveService.create_slot(
		_selected_slot_id,
		name_edit.text,
		RunState.new_run_save(_selected_slot_id, name_edit.text, campaign_id),
	)
	if not result.ok:
		_show_error(result.error)
		name_edit.grab_focus()
		return result
	RunState.reset_new_run(
		_selected_slot_id,
		name_edit.text.strip_edges(),
		campaign_id,
	)
	var campaign := CampaignRegistry.get_campaign(campaign_id)
	TransitionService.request(
		str(campaign.start_scene),
		GrayboxConfig.SAFE_SPAWNS[str(campaign.start_scene)],
		true,
	)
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
	var previous_campaign_id := _selected_campaign_id
	confirm_panel.visible = false
	_confirmation_slot_id = 0
	slot_panel.visible = false
	if _panel_mode == "new" and _slot_from_campaign_selector:
		_slot_from_campaign_selector = false
		_open_campaign_panel()
		_select_campaign_item(_campaign_index(previous_campaign_id))
		return
	main_menu.visible = true
	_panel_mode = ""
	_slot_from_campaign_selector = false
	_selected_slot_id = 0
	_refresh_main()
	new_button.grab_focus()


func _show_error(message: String) -> void:
	error_label.text = message
	error_label.visible = not message.is_empty()


func _operation_error(message: String) -> Dictionary:
	_show_error(message)
	return {"ok": false, "error": message}


func _show_full_slots_prompt() -> void:
	_show_error("All five slots are in use. Select, continue, or delete an existing slot.")
	unsafe_prompt.show_decision(
		"All five save slots are in use. Choose an existing slot to continue or delete one before starting a new run.",
		"CHOOSE SLOT",
		"CANCEL",
	)


func _resolve_full_slot_prompt() -> void:
	_open_slot_panel("continue")


func _cancel_full_slot_prompt() -> void:
	_cancel_slot_panel()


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


func _update_campaign_actions() -> void:
	var campaign := CampaignRegistry.get_campaign(_selected_campaign_id)
	campaign_choose_button.disabled = (
		campaign.is_empty() or not bool(campaign.available)
	)
	campaign_help.text = (
		(
			str(campaign.unavailable_reason)
			if not campaign.is_empty() and not bool(campaign.available)
			else "Arrows choose. Enter/Space selects. Escape cancels."
		)
	)


func _move_campaign_focus(direction: int) -> void:
	if campaign_list.item_count == 0:
		return
	var current := campaign_list.get_selected_items()
	var selected := current[0] if not current.is_empty() else 0
	var next := wrapi(selected + direction, 0, campaign_list.item_count)
	_select_campaign_item(next)


func _campaign_index(campaign_id: String) -> int:
	for index in range(campaign_list.item_count):
		var campaign: Dictionary = campaign_list.get_item_metadata(index)
		if str(campaign.id) == campaign_id:
			return index
	return 0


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
