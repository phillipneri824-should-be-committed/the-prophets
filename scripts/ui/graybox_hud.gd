extends CanvasLayer

const MapSafetyScript = preload("res://scripts/ui/map_safety.gd")
const ItemRegistry = preload("res://scripts/data/item_registry.gd")
const WholeMapViewScript = preload("res://scripts/map/whole_map_view.gd")
## Text parts of the map panel the whole-map picture replaces while it is shown.
const MAP_TEXT_NODES := ["MapTitle", "CurrentLocation", "Sites", "ActiveGate", "Legend", "PauseNotice"]

@export var map_allowed := true

@onready var pause_panel: Panel = %PausePanel
@onready var map_panel: Panel = %MapPanel
@onready var controls: Label = %Controls
@onready var diagnostics: Label = %Diagnostics
@onready var message: Label = %Message
@onready var hint_button: Button = %HintButton
@onready var reset_puzzle_button: Button = %ResetPuzzleButton
@onready var overlay_button: Button = %OverlayButton
@onready var unsafe_prompt = %UnsafeStatePrompt

var _whole_map: Control = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	map_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	# The whole-map picture (story 5.3) fills the map panel; it replaces the text while open.
	_whole_map = WholeMapViewScript.new()
	_whole_map.name = "WholeMap"
	_whole_map.set_anchors_preset(Control.PRESET_FULL_RECT)
	_whole_map.visible = false
	map_panel.add_child(_whole_map)
	%ResumeButton.pressed.connect(_set_pause.bind(false))
	%TitleButton.pressed.connect(_return_to_title)
	%SaveButton.pressed.connect(_request_manual_save)
	overlay_button.pressed.connect(_toggle_graybox_overlays)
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
	call_deferred("_apply_graybox_overlays")
	_apply_graybox_overlays()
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
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		_toggle_graybox_overlays()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause"):
		if map_panel.visible:
			_set_map(false)
		else:
			_set_pause(not pause_panel.visible)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("map"):
		var result := _set_map(not map_panel.visible)
		if not bool(result.ok):
			_show_action_prompt(str(result.reason))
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


func _toggle_graybox_overlays() -> void:
	RunState.show_graybox_overlays = not RunState.show_graybox_overlays
	_apply_graybox_overlays()


func _apply_graybox_overlays() -> void:
	var visible_overlays: bool = RunState.show_graybox_overlays
	controls.visible = visible_overlays
	diagnostics.visible = visible_overlays
	overlay_button.text = "HIDE OVERLAYS (F3)" if visible_overlays else "SHOW OVERLAYS (F3)"
	var current_scene := get_tree().current_scene if is_inside_tree() else null
	if current_scene != null:
		for node_name in ["Location", "Guidance"]:
			var overlay := current_scene.get_node_or_null(node_name) as CanvasItem
			if overlay != null:
				overlay.visible = visible_overlays


func _set_pause(value: bool) -> void:
	if map_panel.visible:
		_set_map(false)
	pause_panel.visible = value
	if value:
		RunState.enter_unsafe_state("menu")
	else:
		RunState.leave_unsafe_state("menu")
	get_tree().paused = value


func _set_map(value: bool) -> Dictionary:
	if not value:
		if not map_panel.visible:
			return {"ok": true, "allowed": false, "reason": "no map open"}
		map_panel.visible = false
		_show_whole_map(false, {})
		RunState.leave_unsafe_state("map")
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
	if RunState.has_unsafe_state():
		return {
			"ok": false,
			"allowed": false,
			"reason": "Map unavailable while the current state is unsafe. Return safely to play.",
		}
	_refresh_map(guidance)
	_show_whole_map(true, guidance)
	map_panel.visible = true
	RunState.enter_unsafe_state("map")
	get_tree().paused = true
	return decision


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


func _map_guidance() -> Dictionary:
	return RunState.map_guidance()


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


## Show the whole-map picture in place of the map panel's text (or restore the text).
func _show_whole_map(value: bool, guidance: Dictionary) -> void:
	if _whole_map == null:
		return
	for node_name in MAP_TEXT_NODES:
		var node := map_panel.get_node_or_null(node_name) as CanvasItem
		if node != null:
			node.visible = not value
	_whole_map.visible = value
	if not value:
		return
	var scene := get_tree().current_scene
	var player: Node2D = null
	if scene != null:
		player = scene.get_node_or_null("Player") as Node2D
	var on_overworld := RunState.current_scene_id == "overworld" and player != null
	var gate: Dictionary = guidance.get("active_gate", {})
	_whole_map.call(
		"refresh",
		player.global_position if on_overworld else Vector2.ZERO,
		on_overworld,
		str(RunState.durable.get("site", "")),
		str(gate.get("to_site", "")),
		"YOU  current location     RING  active gate     M / Esc closes     NO FAST TRAVEL",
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
	pause_panel.visible = false
	map_panel.visible = false
	TransitionService.go_to_title()
