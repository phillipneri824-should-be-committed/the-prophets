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
