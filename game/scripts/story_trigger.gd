extends Node

## Starts a town's story scene on its own (story 6.3). On entering the town it waits START_DELAY
## (pausable, so the fade-in and the chapter-start "Saved" come first), then plays its script if the
## campaign's prophet and chapter match the script's and its played_flag is not set. When SaveGame
## applies a payload (Continue, Load) it stops any scene in progress and checks again for the
## campaign just loaded, so a same-scene Continue replays an unfinished scene from its start.

@export_file("*.json") var script_path := ""
@export var director_path: NodePath = ^"../StoryScene"
## The town's Player, held still while the start delay runs before a scene that will play.
@export var player_path: NodePath = ^"../Player"
## Seconds after entry (or after a load) before the check runs.
@export var start_delay := 0.8

var _script: Dictionary = {}
var _check_tween: Tween
## The Player this trigger locked for the start delay (released if the scene does not start).
var _held_player: Node = null


func _ready() -> void:
	_script = load_script(script_path)
	if _script.is_empty():
		return
	SaveGame.payload_applied.connect(_on_payload_applied)
	_schedule_check()


func _exit_tree() -> void:
	_release_player()
	if SaveGame.payload_applied.is_connected(_on_payload_applied):
		SaveGame.payload_applied.disconnect(_on_payload_applied)


static func load_script(path: String) -> Dictionary:
	if path.is_empty():
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("StoryTrigger: cannot open %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("StoryTrigger: invalid scene script %s" % path)
		return {}
	return parsed


func scene_script() -> Dictionary:
	return _script.duplicate(true)


## True when the loaded campaign should see this scene now.
func should_play() -> bool:
	if _script.is_empty():
		return false
	var campaign: Dictionary = SaveGame.campaign()
	if not Campaign.is_started(campaign):
		return false
	if str(campaign.get("prophet", "")) != str(_script.get("prophet", "")):
		return false
	if str(campaign.get("chapter", "")) != str(_script.get("chapter", "")):
		return false
	var flag := str(_script.get("played_flag", ""))
	return flag.is_empty() or not bool(SaveGame.campaign_flag(flag, false))


## Waiting to check (the start delay is running).
func is_pending() -> bool:
	return _check_tween != null and _check_tween.is_valid() and _check_tween.is_running()


func _on_payload_applied() -> void:
	var director := get_node_or_null(director_path)
	if director != null and bool(director.call("is_playing")):
		director.call("abort")
	_schedule_check()


func _schedule_check() -> void:
	if _check_tween != null and _check_tween.is_valid():
		_check_tween.kill()
	# Hold Jonah at his spawn while the scene is about to start (story 6.4: its walk step assumes
	# where he stands); let him go if the campaign no longer calls for it.
	if should_play():
		_hold_player()
	else:
		_release_player()
	_check_tween = create_tween()
	_check_tween.tween_interval(start_delay)
	_check_tween.tween_callback(_check)


func _check() -> void:
	var director := get_node_or_null(director_path)
	if director != null and bool(director.call("is_playing")):
		_held_player = null  # the playing scene owns the lock
		return
	if not should_play() or director == null:
		_release_player()
		return
	# The director locks Jonah itself as it starts and unlocks him at the end; drop our hold
	# without unlocking.
	director.call("play", _script.duplicate(true))
	if bool(director.call("is_playing")):
		_held_player = null
	else:
		_release_player()


func _hold_player() -> void:
	var player := get_node_or_null(player_path)
	if player == null or not player.has_method("set_controls_locked"):
		return
	player.call("set_controls_locked", true)
	_held_player = player


func _release_player() -> void:
	if is_instance_valid(_held_player) and _held_player.has_method("set_controls_locked"):
		_held_player.call("set_controls_locked", false)
	_held_player = null
