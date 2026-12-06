extends Control

@onready var new_button: Button = %NewButton
@onready var continue_button: Button = %ContinueButton
@onready var error_label: Label = %ErrorLabel
@onready var save_label: Label = %SaveLabel


func _ready() -> void:
	new_button.pressed.connect(_start_new)
	continue_button.pressed.connect(_continue)
	SaveService.error_reported.connect(_show_error)
	_refresh_continue()
	new_button.grab_focus()


func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	match key_event.keycode:
		KEY_UP, KEY_LEFT:
			_move_menu_focus(-1)
			get_viewport().set_input_as_handled()
		KEY_DOWN, KEY_RIGHT:
			_move_menu_focus(1)
			get_viewport().set_input_as_handled()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_activate_focused_button()
			get_viewport().set_input_as_handled()


func _refresh_continue() -> void:
	continue_button.disabled = not SaveService.has_save()
	if not SaveService.has_save():
		save_label.text = "No autosave yet"
		return
	var inspected := SaveService.inspect_save()
	save_label.text = (
		"Autosave ready: %s" % inspected.scene_id
		if inspected.ok
		else "Autosave blocked: %s" % inspected.error
	)


func _start_new() -> void:
	RunState.reset_new_run()
	TransitionService.request("town", GrayboxConfig.SAFE_SPAWNS["town"], true)


func _continue() -> void:
	var result := SaveService.continue_run()
	if not result.ok:
		_show_error(result.error)


func _show_error(message: String) -> void:
	error_label.text = message
	error_label.visible = true


func _move_menu_focus(direction: int) -> void:
	var buttons := _enabled_menu_buttons()
	if buttons.is_empty():
		return
	var focused := get_viewport().gui_get_focus_owner()
	var current := buttons.find(focused)
	var next := wrapi((0 if current == -1 else current) + direction, 0, buttons.size())
	buttons[next].grab_focus()


func _activate_focused_button() -> void:
	var focused := get_viewport().gui_get_focus_owner()
	if focused in _enabled_menu_buttons():
		(focused as Button).pressed.emit()


func _enabled_menu_buttons() -> Array[Button]:
	var buttons: Array[Button] = []
	for button in [new_button, continue_button]:
		if not button.disabled:
			buttons.append(button)
	return buttons
