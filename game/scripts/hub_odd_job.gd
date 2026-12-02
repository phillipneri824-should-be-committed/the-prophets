extends Node

## Hub-local odd-job: idle → active → completed (per town visit; not saved).

enum Status { IDLE, ACTIVE, COMPLETED }

signal status_changed(new_status: Status)

const ACTION_ACCEPT := "odd_job_accept"
const TOAST_DURATION_SEC := 3.5

var _status := Status.IDLE

@onready var _toast: Label = %OddJobToast


func get_status() -> Status:
	return _status


func is_active() -> bool:
	return _status == Status.ACTIVE


func is_completed() -> bool:
	return _status == Status.COMPLETED


func accept_job() -> void:
	if _status != Status.IDLE:
		return
	_status = Status.ACTIVE
	status_changed.emit(_status)


func abandon_if_active() -> void:
	if _status != Status.ACTIVE:
		return
	_status = Status.IDLE
	status_changed.emit(_status)
	_hide_toast()


func try_complete_objective() -> bool:
	if _status != Status.ACTIVE:
		return false
	_status = Status.COMPLETED
	status_changed.emit(_status)
	_show_done_toast()
	return true


func handle_dialogue_action(action: String) -> void:
	if action == ACTION_ACCEPT:
		accept_job()


func patch_dialogue_tree(tree: Dictionary) -> Dictionary:
	var patched := tree.duplicate(true)
	var nodes: Variant = patched.get("nodes", {})
	if typeof(nodes) != TYPE_DICTIONARY:
		return patched
	var nodes_copy: Dictionary = nodes.duplicate(true)

	match _status:
		Status.COMPLETED:
			patched["start"] = "greeting_helped"
		Status.ACTIVE:
			patched["start"] = "greeting_active"
		Status.IDLE:
			patched["start"] = "greeting"
			var greeting: Variant = nodes_copy.get("greeting", {})
			if typeof(greeting) == TYPE_DICTIONARY:
				var g: Dictionary = greeting.duplicate(true)
				var choices: Variant = g.get("choices", [])
				if typeof(choices) == TYPE_ARRAY:
					var list: Array = choices.duplicate(true)
					list.append(
						{
							"label": "Need a hand with anything?",
							"next": "odd_job_offer",
						}
					)
					g["choices"] = list
					nodes_copy["greeting"] = g

	patched["nodes"] = nodes_copy
	return patched


func _show_done_toast() -> void:
	if _toast == null:
		return
	_toast.text = "Odd-job done!"
	_toast.visible = true
	var timer := get_tree().create_timer(TOAST_DURATION_SEC)
	timer.timeout.connect(_hide_toast)


func _hide_toast() -> void:
	if _toast != null:
		_toast.visible = false