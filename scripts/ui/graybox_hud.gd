extends CanvasLayer

const ItemRegistry = preload("res://scripts/data/item_registry.gd")

@export var map_allowed := true

@onready var pause_panel: Panel = %PausePanel
@onready var map_panel: Panel = %MapPanel
@onready var diagnostics: Label = %Diagnostics
@onready var message: Label = %Message
@onready var hint_button: Button = %HintButton
@onready var reset_puzzle_button: Button = %ResetPuzzleButton
@onready var unsafe_prompt = %UnsafeStatePrompt


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	map_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	%ResumeButton.pressed.connect(_set_pause.bind(false))
	%TitleButton.pressed.connect(_return_to_title)
	%SaveButton.pressed.connect(_request_manual_save)
	%QuitButton.pressed.connect(_request_quit)
	hint_button.pressed.connect(_request_hint)
	reset_puzzle_button.pressed.connect(_reset_puzzle)
	RunState.state_changed.connect(_refresh)
	SaveService.error_reported.connect(_show_message)
	SaveService.save_written.connect(_on_save_written)
	SaveService.exit_blocked.connect(_on_exit_blocked)
	unsafe_prompt.decision_confirmed.connect(_dismiss_action_prompt)
	unsafe_prompt.decision_cancelled.connect(_dismiss_action_prompt)
	call_deferred("_connect_puzzle_feedback")
	_refresh()


func _exit_tree() -> void:
	if RunState.state_changed.is_connected(_refresh):
		RunState.state_changed.disconnect(_refresh)
	if SaveService.error_reported.is_connected(_show_message):
		SaveService.error_reported.disconnect(_show_message)
	if SaveService.save_written.is_connected(_on_save_written):
		SaveService.save_written.disconnect(_on_save_written)
	if SaveService.exit_blocked.is_connected(_on_exit_blocked):
		SaveService.exit_blocked.disconnect(_on_exit_blocked)


func _unhandled_input(event: InputEvent) -> void:
	if unsafe_prompt.visible:
		return
	if event.is_action_pressed("pause"):
		if map_panel.visible:
			_set_map(false)
		else:
			_set_pause(not pause_panel.visible)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("map"):
		if not map_allowed or RunState.has_unsafe_state():
			var result := SaveService.request_safe_action("map")
			_show_action_prompt(
				str(result.get(
					"prompt",
					"The map is unavailable right now. Return safely to play.",
				))
			)
		else:
			_set_map(not map_panel.visible)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("hint") and not pause_panel.visible:
		_request_hint()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("puzzle_reset") and not pause_panel.visible:
		_reset_puzzle()
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	_refresh()


func _refresh() -> void:
	var hp: int = int(RunState.transient.get("player_hp", GrayboxConfig.STARTING_HP))
	var protection := float(RunState.transient.get("protection_remaining", 0.0))
	var protection_text := (
		"PROTECTED %.1fs" % protection
		if protection > 0.0
		else "PROTECTION READY"
	)
	var inventory: Dictionary = RunState.durable.get("inventory", {})
	var optional_items: Array = inventory.get("optional_items", [])
	var protected_keys: Array = inventory.get("protected_key_items", [])
	var rewards: Array = RunState.durable.get("rewards", [])
	diagnostics.text = (
		"SCENE %s   HP %d/%d   %s\nCHECKPOINT %s   OPTIONAL %d/%d   KEYS %d   TROPHIES %d"
		% [
		RunState.current_scene_id.to_upper(),
		hp,
		GrayboxConfig.STARTING_HP,
		protection_text,
		RunState.durable.get("checkpoint_id", "none"),
		optional_items.size(),
		ItemRegistry.OPTIONAL_CAPACITY,
		protected_keys.size(),
		rewards.size(),
	]
	)


func _show_message(text: String) -> bool:
	if not is_inside_tree():
		return false
	message.text = text
	message.visible = true
	get_tree().create_timer(3.0).timeout.connect(func(): message.visible = false)
	return true


func _on_save_written(_path: String) -> void:
	_show_message("Autosave committed at a safe boundary.")


func _set_pause(value: bool) -> void:
	if map_panel.visible:
		_set_map(false)
	pause_panel.visible = value
	if value:
		RunState.enter_unsafe_state("menu")
	else:
		RunState.leave_unsafe_state("menu")
	get_tree().paused = value


func _set_map(value: bool) -> void:
	if pause_panel.visible:
		return
	map_panel.visible = value
	if value:
		RunState.enter_unsafe_state("map")
	else:
		RunState.leave_unsafe_state("map")
	get_tree().paused = value


func _return_to_title() -> void:
	var result := _request_pause_safe_action("return_to_title")
	if not result.ok:
		_show_action_prompt(str(result.get("prompt", result.get("error", ""))))
		return
	_exit_to_title()


func _request_manual_save() -> Dictionary:
	var result := _request_pause_safe_action("save")
	if not result.ok:
		_show_action_prompt(str(result.get("prompt", result.get("error", ""))))
	return result


func _request_quit() -> void:
	var result := _request_pause_safe_action("quit")
	if not result.ok:
		_show_action_prompt(str(result.get("prompt", result.get("error", ""))))
	elif bool(result.get("continue_exit", false)):
		get_tree().paused = false
		get_tree().quit()


func _connect_puzzle_feedback() -> void:
	var current_scene := get_tree().current_scene
	if current_scene == null:
		return
	var puzzle := current_scene.get_node_or_null("LocalPuzzle")
	if puzzle == null:
		hint_button.visible = false
		reset_puzzle_button.visible = false
		return
	puzzle.feedback_requested.connect(_show_message)


func _request_hint() -> void:
	if get_tree().paused or pause_panel.visible or map_panel.visible:
		return
	var current_scene := get_tree().current_scene
	if current_scene == null:
		return
	var puzzle := current_scene.get_node_or_null("LocalPuzzle")
	if puzzle != null:
		puzzle.request_hint()


func _reset_puzzle() -> void:
	if get_tree().paused or pause_panel.visible or map_panel.visible:
		return
	var current_scene := get_tree().current_scene
	if current_scene == null:
		return
	var puzzle := current_scene.get_node_or_null("LocalPuzzle")
	if puzzle != null:
		puzzle.reset_local_puzzle()


func _show_action_prompt(text: String) -> void:
	unsafe_prompt.show_decision(
		text if not text.is_empty() else "That action is unavailable. Nothing was saved.",
		"BACK",
		"CANCEL",
	)


func _request_pause_safe_action(action: String) -> Dictionary:
	var paused_for_menu := pause_panel.visible
	if paused_for_menu:
		RunState.leave_unsafe_state("menu")
	var result := SaveService.request_safe_action(action)
	if paused_for_menu and not bool(result.get("continue_exit", false)):
		RunState.enter_unsafe_state("menu")
	return result


func _on_exit_blocked(_message: String, _action: String) -> void:
	if not is_inside_tree() or unsafe_prompt.visible:
		return
	_show_action_prompt(_message)


func _dismiss_action_prompt() -> void:
	if pause_panel.visible:
		%ResumeButton.grab_focus()


func _exit_to_title() -> void:
	get_tree().paused = false
	RunState.clear_unsafe_states()
	get_tree().change_scene_to_file("res://scenes/graybox/title.tscn")
