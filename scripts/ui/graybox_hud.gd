extends CanvasLayer

@export var map_allowed := true

@onready var pause_panel: Panel = %PausePanel
@onready var map_panel: Panel = %MapPanel
@onready var diagnostics: Label = %Diagnostics
@onready var message: Label = %Message


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	map_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	%ResumeButton.pressed.connect(_set_pause.bind(false))
	%TitleButton.pressed.connect(_return_to_title)
	RunState.state_changed.connect(_refresh)
	SaveService.error_reported.connect(_show_message)
	SaveService.save_written.connect(func(_path: String): _show_message("Autosave committed at a safe boundary."))
	_refresh()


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


func _refresh() -> void:
	var hp: int = int(RunState.transient.get("player_hp", GrayboxConfig.STARTING_HP))
	diagnostics.text = "SCENE %s   HP %d   CHECKPOINT %s" % [
		RunState.current_scene_id.to_upper(),
		hp,
		RunState.durable.get("checkpoint_id", "none"),
	]


func _show_message(text: String) -> void:
	message.text = text
	message.visible = true
	get_tree().create_timer(3.0).timeout.connect(func(): message.visible = false)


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
