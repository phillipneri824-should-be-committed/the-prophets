extends CharacterBody2D

## Visual cue for the call gathering place. The required call auto-starts on town entry.

@onready var status_label: Label = $Status
@onready var skyward_hint: ColorRect = $SkywardHint


func _ready() -> void:
	refresh()
	if not RunState.state_changed.is_connected(refresh):
		RunState.state_changed.connect(refresh)


func _exit_tree() -> void:
	if RunState.state_changed.is_connected(refresh):
		RunState.state_changed.disconnect(refresh)


func interact() -> void:
	# Required call is auto-started; marker remains a readable landmark only.
	pass


## A landmark never acts, so it never takes E away from a villager in reach.
func can_interact() -> bool:
	return false


func refresh() -> void:
	var flags: Dictionary = RunState.durable.get("story_flags", {})
	var done := bool(flags.get("heard_call", false))
	status_label.text = "CALL REMEMBERED" if done else "CALL PLACE"
	skyward_hint.visible = not done
	skyward_hint.color = Color(0.95, 0.9, 0.55, 0.35 if not done else 0.0)
