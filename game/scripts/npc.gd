extends Area2D

const DialogueTreeLoader = preload("res://scripts/dialogue_tree_loader.gd")

## Friendly town NPC: interact to talk; light attack only react_to_hit.

@export var dialogue_path: String = "res://data/harbor_friend_dialogue.json"
@export var display_name: String = "Harbor Friend"
## Talkable only once this campaign flag is true ("" = always), e.g. Gath-hepher's neighbour after
## the call (story 6.4). Until then: no prompt, no name tag, no chat.
@export var requires_flag: String = ""
## Text of the name tag over the head ("" keeps the scene's).
@export var name_tag: String = ""

var _player_near := false
var _talkable_shown := true
var _reacting := false
var _annoyance := 0

@onready var _prompt: Label = $Prompt
@onready var _interact_zone: Area2D = $InteractZone


func _ready() -> void:
	_interact_zone.body_entered.connect(_on_body_entered)
	_interact_zone.body_exited.connect(_on_body_exited)
	call_deferred("_bind_dialogue_ui")
	var tag := get_node_or_null("NameTag") as Label
	if tag != null and not name_tag.is_empty():
		tag.text = name_tag
	# A gated NPC watches for its flag (set when a story scene ends) and Jonah's lock.
	set_process(not requires_flag.is_empty())
	_update_prompt()


func _process(_delta: float) -> void:
	if can_talk() != _talkable_shown:
		_update_prompt()


## Can Jonah talk to this NPC now? Not before its requires_flag, and not while he is locked (a story
## scene or another chat).
func can_talk() -> bool:
	if not requires_flag.is_empty() and not bool(SaveGame.campaign_flag(requires_flag, false)):
		return false
	var player := _find_player()
	if player != null and player.has_method("is_controls_locked") and bool(player.call("is_controls_locked")):
		return false
	return true


func _find_player() -> Node:
	var scene := get_tree().current_scene if is_inside_tree() else null
	return scene.get_node_or_null("Player") if scene != null else null


func _bind_dialogue_ui() -> void:
	var ui := _find_dialogue_ui()
	if ui == null or not ui.has_signal("dialogue_closed"):
		return
	if not ui.dialogue_closed.is_connected(_on_dialogue_closed):
		ui.dialogue_closed.connect(_on_dialogue_closed)


func _on_dialogue_closed() -> void:
	_update_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if not _player_near:
		return
	if _is_input_echo(event):
		return
	if event.is_action_pressed("interact"):
		if not can_talk():
			return  # gated or Jonah locked: leave the press to the scene or chat
		_try_open_dialogue()
		get_viewport().set_input_as_handled()


func _is_input_echo(event: InputEvent) -> bool:
	if event is InputEventKey:
		return (event as InputEventKey).echo
	if event is InputEventJoypadButton:
		return (event as InputEventJoypadButton).echo
	return false


func react_to_hit() -> void:
	_annoyance += 1
	if _reacting:
		return
	_reacting = true

	var bang := get_node_or_null("Bang") as Label
	if bang:
		bang.visible = true
	var sprite := get_node_or_null("Sprite") as AnimatedSprite2D
	if sprite != null and sprite.sprite_frames.has_animation(&"react"):
		sprite.play(&"react")

	var base_y := position.y
	var tween := create_tween()
	tween.tween_property(self, "position:y", base_y - 7.0, 0.08)
	tween.tween_property(self, "position:y", base_y, 0.14)
	await tween.finished

	if bang:
		bang.visible = false
	if sprite != null and sprite.sprite_frames.has_animation(&"idle_down"):
		sprite.play(&"idle_down")
	_reacting = false


func get_annoyance() -> int:
	return _annoyance


func get_dialogue_tree() -> Dictionary:
	var tree := DialogueTreeLoader.load_json(dialogue_path)
	# The odd job sets the visit's opening; the blessing offer then joins the helped greeting.
	for patcher_name in ["HubOddJob", "HubUpgrade"]:
		var patcher := _find_up(patcher_name)
		if patcher != null and patcher.has_method("patch_dialogue_tree"):
			tree = patcher.patch_dialogue_tree(tree)
	return tree


func _find_up(node_name: String) -> Node:
	var node: Node = self
	while node != null:
		var found := node.get_node_or_null(node_name)
		if found != null:
			return found
		node = node.get_parent()
	return null


func _find_dialogue_ui() -> Node:
	var scene := get_tree().current_scene
	if scene != null:
		var on_scene := scene.get_node_or_null("DialogueUI")
		if on_scene != null:
			return on_scene
	for child in get_tree().root.get_children():
		var nested := child.get_node_or_null("DialogueUI")
		if nested != null:
			return nested
	return null


func _try_open_dialogue() -> void:
	var ui := _find_dialogue_ui()
	if ui == null or not ui.has_method("open_dialogue"):
		push_error("NPC: DialogueUI missing on scene")
		return
	if ui.is_open():
		return
	var tree := get_dialogue_tree()
	ui.open_dialogue(tree, self)
	_update_prompt()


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
	_talkable_shown = can_talk()
	var dialogue_open := false
	var ui := _find_dialogue_ui()
	if ui != null and ui.has_method("is_open"):
		dialogue_open = ui.is_open()
	_prompt.visible = _player_near and not dialogue_open and _talkable_shown
	# The speaker bubble's tail sits where the name tag is; hide the tag while the chat is open. A
	# gated NPC shows no tag until its flag is set.
	var unlocked := requires_flag.is_empty() or bool(SaveGame.campaign_flag(requires_flag, false))
	var tag := get_node_or_null("NameTag") as CanvasItem
	if tag != null:
		tag.visible = not dialogue_open and unlocked
