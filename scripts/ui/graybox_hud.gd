extends CanvasLayer

const ItemRegistry = preload("res://scripts/data/item_registry.gd")

@export var map_allowed := true

@onready var pause_panel: Panel = %PausePanel
@onready var map_panel: Panel = %MapPanel
@onready var diagnostics: Label = %Diagnostics
@onready var message: Label = %Message
@onready var hint_button: Button = %HintButton
@onready var reset_puzzle_button: Button = %ResetPuzzleButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	map_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	%ResumeButton.pressed.connect(_set_pause.bind(false))
	%TitleButton.pressed.connect(_return_to_title)
	hint_button.pressed.connect(_request_hint)
	reset_puzzle_button.pressed.connect(_reset_puzzle)
	RunState.state_changed.connect(_refresh)
	SaveService.error_reported.connect(_show_message)
	SaveService.save_written.connect(_on_save_written)
	call_deferred("_connect_puzzle_feedback")
	_refresh()


func _exit_tree() -> void:
	if RunState.state_changed.is_connected(_refresh):
		RunState.state_changed.disconnect(_refresh)
	if SaveService.error_reported.is_connected(_show_message):
		SaveService.error_reported.disconnect(_show_message)
	if SaveService.save_written.is_connected(_on_save_written):
		SaveService.save_written.disconnect(_on_save_written)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if map_panel.visible:
			_set_map(false)
		else:
			_set_pause(not pause_panel.visible)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("map") and map_allowed:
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
	get_tree().paused = value


func _set_map(value: bool) -> void:
	if pause_panel.visible:
		return
	map_panel.visible = value
	get_tree().paused = value


func _return_to_title() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/graybox/title.tscn")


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
