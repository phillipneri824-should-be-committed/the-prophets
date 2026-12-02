extends CanvasLayer

const DialogueTreeLoader = preload("res://scripts/dialogue_tree_loader.gd")

signal dialogue_closed
signal choice_action(action: String)

@onready var _speaker: Label = %Speaker
@onready var _line: Label = %Line
@onready var _choices: VBoxContainer = %Choices
@onready var _leave_btn: Button = %LeaveButton

var _open := false
var _tree: Dictionary = {}
var _current_node: String = ""
var _choice_buttons: Array[Button] = []


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_leave_btn.pressed.connect(_on_leave_pressed)


func is_open() -> bool:
	return _open


func open_dialogue(tree: Dictionary, default_speaker: String = "") -> void:
	if tree.is_empty():
		push_error("DialogueUI: empty tree")
		return
	_tree = tree.duplicate(true)
	var start_id := str(tree.get("start", ""))
	if start_id.is_empty() or DialogueTreeLoader.node_for(_tree, start_id).is_empty():
		push_error("DialogueUI: invalid start node")
		return
	_open = true
	visible = true
	get_tree().paused = true
	_show_node(start_id, default_speaker)


func close_dialogue() -> void:
	if not _open:
		return
	_open = false
	visible = false
	_tree.clear()
	_current_node = ""
	_clear_choices()
	get_tree().paused = false
	dialogue_closed.emit()


func get_current_node_id() -> String:
	return _current_node


func choose_option_by_index(index: int) -> bool:
	if not _open or index < 0 or index >= _choice_buttons.size():
		return false
	_choice_buttons[index].emit_signal("pressed")
	return true


func _show_node(node_id: String, fallback_speaker: String) -> void:
	_current_node = node_id
	var node := DialogueTreeLoader.node_for(_tree, node_id)
	if node.is_empty():
		push_error("DialogueUI: missing node %s — closing" % node_id)
		close_dialogue()
		return

	var speaker := str(node.get("speaker", fallback_speaker))
	if speaker.is_empty():
		speaker = fallback_speaker
	_speaker.text = speaker
	_line.text = str(node.get("text", ""))

	_clear_choices()
	var choices: Variant = node.get("choices", [])
	if typeof(choices) != TYPE_ARRAY:
		push_error("DialogueUI: node %s choices is not an array — closing" % node_id)
		close_dialogue()
		return

	for i in choices.size():
		var choice: Variant = choices[i]
		if typeof(choice) != TYPE_DICTIONARY:
			continue
		var label := str(choice.get("label", "…"))
		var next_id := str(choice.get("next", DialogueTreeLoader.END_ID))
		var action := str(choice.get("action", ""))
		var btn := Button.new()
		btn.text = label
		btn.pressed.connect(_on_choice_pressed.bind(next_id, action))
		_choices.add_child(btn)
		_choice_buttons.append(btn)

	if _choice_buttons.is_empty():
		var end_btn := Button.new()
		end_btn.text = "Bye"
		end_btn.pressed.connect(_on_choice_pressed.bind(DialogueTreeLoader.END_ID))
		_choices.add_child(end_btn)
		_choice_buttons.append(end_btn)


func _on_choice_pressed(next_id: String, action: String = "") -> void:
	if not action.is_empty():
		choice_action.emit(action)
	var resolved := DialogueTreeLoader.resolve_next(_tree, next_id)
	if resolved == DialogueTreeLoader.END_ID:
		close_dialogue()
		return
	_show_node(resolved, _speaker.text)


func _on_leave_pressed() -> void:
	close_dialogue()


func _clear_choices() -> void:
	_choice_buttons.clear()
	for child in _choices.get_children():
		child.queue_free()