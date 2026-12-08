extends CanvasLayer

const MapSafetyScript = preload("res://scripts/ui/map_safety.gd")
const CampaignRegistryScript = preload("res://scripts/data/campaign_registry.gd")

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
	elif event.is_action_pressed("map"):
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
	diagnostics.text = "SCENE %s   HP %d/%d   %s\nCHECKPOINT %s" % [
		RunState.current_scene_id.to_upper(),
		hp,
		GrayboxConfig.STARTING_HP,
		protection_text,
		RunState.durable.get("checkpoint_id", "none"),
	]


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


func _set_map(value: bool) -> Dictionary:
	if not value:
		if not map_panel.visible:
			return {"ok": true, "allowed": false, "reason": "no map open"}
		map_panel.visible = false
		if not pause_panel.visible:
			get_tree().paused = false
		return {"ok": true, "allowed": false, "reason": "closed"}
	var guidance := _map_guidance()
	var decision: Dictionary = MapSafetyScript.evaluate({
		"scene_id": RunState.current_scene_id,
		"map_allowed": map_allowed,
		"safe_scene_ids": guidance.get("safe_scene_ids", []),
		"transitioning": TransitionService.is_transitioning(),
		"world_paused": get_tree().paused,
		"pause_visible": pause_panel.visible,
		"dialogue_active": RunState.transient.get("dialogue_active", false),
		"modal_active": RunState.transient.get("modal_active", false),
		"interaction_active": RunState.transient.get("interaction_active", false),
	})
	if not bool(decision.ok):
		_show_message(str(decision.reason))
		return decision
	_refresh_map(guidance)
	map_panel.visible = true
	get_tree().paused = true
	return decision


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


func _map_guidance() -> Dictionary:
	var campaign := CampaignRegistryScript.get_campaign(RunState.selected_campaign_id)
	if campaign.is_empty():
		campaign = CampaignRegistryScript.get_campaign(
			CampaignRegistryScript.DEFAULT_CAMPAIGN_ID
		)
	return campaign.get("map_guidance", {})


func _refresh_map(guidance: Dictionary) -> void:
	var title: Label = %MapTitle
	var current: Label = %CurrentLocation
	var sites: Label = %Sites
	var gate: Label = %ActiveGate
	var legend: Label = %Legend
	title.text = str(guidance.get("title", "WHOLE MAP"))
	var site_lines: Array[String] = []
	var current_name := "Unknown location"
	for raw_site in guidance.get("sites", []):
		var site: Dictionary = raw_site
		var marker := str(site.get("marker", "[S]"))
		var is_current := str(site.id) == RunState.current_scene_id
		if is_current:
			marker = "[YOU]"
			current_name = str(site.name)
		site_lines.append(
			"%s  %s — %s" % [
				marker,
				site.name,
				site.get("description", "Registered site"),
			]
		)
	current.text = "CURRENT LOCATION  •  [YOU] %s" % current_name
	sites.text = "\n".join(site_lines)
	var active_gate: Dictionary = guidance.get("active_gate", {})
	gate.text = "[GATE]  %s" % active_gate.get("label", "ACTIVE GATE UNAVAILABLE")
	legend.text = "%s\nNO FAST TRAVEL • M / Esc closes map" % guidance.get(
		"legend", "[YOU] current location   [S] site marker"
	)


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
