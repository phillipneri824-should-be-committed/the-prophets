extends Area2D

## Campfire InteractZone: prompt + open HubUpgrade offer/maxed panel.

@onready var _prompt: Label = $Prompt

var _player_near := false
var _upgrade: Node = null


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	call_deferred("_bind_upgrade")
	_update_prompt()


func _bind_upgrade() -> void:
	var node: Node = self
	while node != null:
		var upgrade := node.get_node_or_null("HubUpgrade")
		if upgrade != null:
			_upgrade = upgrade
			break
		node = node.get_parent()
	if _upgrade != null and _upgrade.has_signal("panel_closed"):
		if not _upgrade.panel_closed.is_connected(_on_upgrade_panel_closed):
			_upgrade.panel_closed.connect(_on_upgrade_panel_closed)


func _on_upgrade_panel_closed() -> void:
	_update_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if not _player_near:
		return
	if _is_input_echo(event):
		return
	if event.is_action_pressed("interact"):
		if _upgrade != null and _upgrade.has_method("open_panel"):
			_upgrade.call("open_panel")
			get_viewport().set_input_as_handled()
		_update_prompt()


func _is_input_echo(event: InputEvent) -> bool:
	if event is InputEventKey:
		return (event as InputEventKey).echo
	if event is InputEventJoypadButton:
		return (event as InputEventJoypadButton).echo
	return false


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.name == "Player":
		_player_near = true
		_update_prompt()


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and body.name == "Player":
		_player_near = false
		_update_prompt()


func _update_prompt() -> void:
	if _prompt == null:
		return
	var upgrade_open := false
	if _upgrade != null and _upgrade.has_method("is_open"):
		upgrade_open = bool(_upgrade.call("is_open"))
	_prompt.visible = _player_near and not upgrade_open
