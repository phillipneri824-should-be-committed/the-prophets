extends PanelContainer

const UiTheme = preload("res://scripts/ui/ui_theme.gd")

signal decision_confirmed
signal decision_cancelled

@onready var message_label: Label = %PromptMessage
@onready var confirm_button: Button = %PromptConfirmButton
@onready var cancel_button: Button = %PromptCancelButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	# Paper card with ink text, like the prototype's dialog boxes.
	UiTheme.style_panel(self)
	UiTheme.style_text(message_label, UiTheme.SIZE_BODY, UiTheme.INK)
	UiTheme.style_button(confirm_button)
	UiTheme.style_button(cancel_button)
	confirm_button.pressed.connect(_confirm_decision)
	cancel_button.pressed.connect(_cancel_decision)


func show_decision(
	message: String,
	confirm_text: String = "BACK",
	cancel_text: String = "CANCEL",
) -> void:
	message_label.text = message
	confirm_button.text = confirm_text
	cancel_button.text = cancel_text
	visible = true
	confirm_button.grab_focus()


func _confirm_decision() -> void:
	visible = false
	decision_confirmed.emit()


func _cancel_decision() -> void:
	visible = false
	decision_cancelled.emit()


func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if key.keycode == KEY_ESCAPE:
		_cancel_decision()
		get_viewport().set_input_as_handled()
	elif key.keycode in [KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		var focus := get_viewport().gui_get_focus_owner()
		(confirm_button if focus != confirm_button else cancel_button).grab_focus()
		get_viewport().set_input_as_handled()
	elif key.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		var focused := get_viewport().gui_get_focus_owner()
		if focused == cancel_button:
			_cancel_decision()
		else:
			_confirm_decision()
		get_viewport().set_input_as_handled()
