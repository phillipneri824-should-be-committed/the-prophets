extends Node2D

## Town hub instance (Joppa / Jerusalem): entry uses travel handoff autosave.

@export var town_id: String = "encampment"


func _ready() -> void:
	_apply_signage()
	_apply_overworld_return_portal()
	_wire_odd_job()
	_wire_upgrade()
	var player := $Player as CharacterBody2D
	if player == null:
		push_error("HubTown: missing Player")
		return
	SaveGame.initialize_start_checkpoint(player.global_position, town_id)
	SaveGame.try_entry_autosave(player)


func _wire_odd_job() -> void:
	var odd_job := get_node_or_null("HubOddJob")
	var ui := get_node_or_null("DialogueUI")
	if odd_job == null:
		push_error("HubTown: missing HubOddJob")
	if ui == null:
		push_error("HubTown: missing DialogueUI")
	if odd_job == null or ui == null:
		return
	if ui.has_signal("choice_action") and not ui.choice_action.is_connected(odd_job.handle_dialogue_action):
		ui.choice_action.connect(odd_job.handle_dialogue_action)


func _wire_upgrade() -> void:
	var upgrade := get_node_or_null("HubUpgrade")
	if upgrade == null:
		push_error("HubTown: missing HubUpgrade")



func _apply_signage() -> void:
	var sign := $World/HubSign as Label
	var sub := $World/HubSubSign as Label
	if sign == null:
		return
	match town_id:
		"joppa":
			sign.text = "Joppa"
			if sub != null:
				sub.text = "Coast — harbor and market"
		"jerusalem":
			sign.text = "Jerusalem"
			if sub != null:
				sub.text = "Highlands — the holy city"
		_:
			sign.text = "Encampment"
			if sub != null:
				sub.text = "Between chapters — rest, then go on"


func _apply_overworld_return_portal() -> void:
	var portal := $World/OverworldExit
	if portal == null:
		return
	portal.set("use_pending_overworld_spawn", true)
	portal.set("pending_overworld_spawn", _overworld_spawn_for_town())
	portal.set("request_arrival_autosave", true)


func _overworld_spawn_for_town() -> Vector2:
	match town_id:
		"joppa":
			return Vector2(640, 1000)
		"jerusalem":
			return Vector2(2240, 700)
		_:
			return Vector2(640, 1000)