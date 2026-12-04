extends Node

## Traveler's Blessing: take once for a durable move-speed bump. The Harbor Friend offers it in
## conversation once this visit's odd job is done (story 6.2; it used to be a campfire panel).

const ACTION_ACCEPT := "upgrade_accept"
const TOAST_DURATION_SEC := 3.5
const ASK_LABEL := "Could you bless me for the road?"
const OFFER_NODE := "blessing_offer"
const OFFER_TEXT := "Rest by the fire, friend, and take a blessing for the road: a lasting spring in your step."
const TAKE_LABEL := "I'll take the blessing."
const DECLINE_LABEL := "Not right now."

@onready var _toast: Label = %UpgradeToast


func is_taken() -> bool:
	if SaveGame.has_method("is_speed_blessing") and bool(SaveGame.call("is_speed_blessing")):
		return true
	var player := _find_player()
	if player != null and player.has_method("is_speed_blessed"):
		return bool(player.call("is_speed_blessed"))
	return false


func is_odd_job_completed() -> bool:
	var odd_job := _find_odd_job()
	if odd_job == null:
		return false
	if odd_job.has_method("is_completed"):
		return bool(odd_job.call("is_completed"))
	return false


## Offered only after this visit's odd job is done, and only until it is taken.
func is_available() -> bool:
	return not is_taken() and is_odd_job_completed()


func accept_blessing() -> void:
	if not is_available():
		return
	var player := _find_player()
	if SaveGame.has_method("grant_speed_blessing"):
		SaveGame.call("grant_speed_blessing")
	if player != null and player.has_method("apply_speed_blessing"):
		player.call("apply_speed_blessing")
	_show_taken_toast()


func handle_dialogue_action(action: String) -> void:
	if action == ACTION_ACCEPT:
		accept_blessing()


## Adds the blessing ask to the helped greeting while the blessing is available. Run after the
## odd job's patch, which opens a completed visit on "greeting_helped".
func patch_dialogue_tree(tree: Dictionary) -> Dictionary:
	if not is_available():
		return tree
	var patched := tree.duplicate(true)
	var nodes: Variant = patched.get("nodes", {})
	if typeof(nodes) != TYPE_DICTIONARY:
		return patched
	var nodes_copy: Dictionary = (nodes as Dictionary).duplicate(true)
	var helped: Variant = nodes_copy.get("greeting_helped", {})
	if typeof(helped) != TYPE_DICTIONARY:
		return patched
	var greeting: Dictionary = (helped as Dictionary).duplicate(true)
	var choices: Variant = greeting.get("choices", [])
	var list: Array = (choices as Array).duplicate(true) if typeof(choices) == TYPE_ARRAY else []
	list.append({"label": ASK_LABEL, "next": OFFER_NODE})
	greeting["choices"] = list
	nodes_copy["greeting_helped"] = greeting
	nodes_copy[OFFER_NODE] = {
		"speaker": "Harbor Friend",
		"text": OFFER_TEXT,
		"choices": [
			{"label": TAKE_LABEL, "next": "__end__", "action": ACTION_ACCEPT},
			{"label": DECLINE_LABEL, "next": "__end__"},
		],
	}
	patched["nodes"] = nodes_copy
	return patched


func _find_odd_job() -> Node:
	var parent := get_parent()
	if parent != null:
		var sibling := parent.get_node_or_null("HubOddJob")
		if sibling != null:
			return sibling
	if not is_inside_tree():
		return null
	var scene := get_tree().current_scene
	if scene != null:
		return scene.get_node_or_null("HubOddJob")
	return null


func _show_taken_toast() -> void:
	if _toast == null:
		return
	_toast.text = "Blessing taken!"
	_toast.visible = true
	var timer := get_tree().create_timer(TOAST_DURATION_SEC)
	timer.timeout.connect(_hide_toast)


func _hide_toast() -> void:
	if _toast != null:
		_toast.visible = false


func _find_player() -> CharacterBody2D:
	var parent := get_parent()
	if parent != null:
		var on_parent := parent.get_node_or_null("Player") as CharacterBody2D
		if on_parent != null:
			return on_parent
	if not is_inside_tree():
		return null
	var scene := get_tree().current_scene
	if scene != null:
		return scene.get_node_or_null("Player") as CharacterBody2D
	return null
