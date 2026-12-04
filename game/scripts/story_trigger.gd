extends Node

## Starts a town's story scene on its own (story 6.3). On entering the town it waits START_DELAY
## (pausable, so the fade-in and the chapter-start "Saved" come first), then plays its script if the
## campaign's prophet and chapter match the script's and its played_flag is not set. When SaveGame
## applies a payload (Continue, Load) it stops any scene in progress and checks again for the
## campaign just loaded, so a same-scene Continue replays an unfinished scene from its start.

@export_file("*.json") var script_path := ""
@export var director_path: NodePath = ^"../StoryScene"
## Seconds after entry (or after a load) before the check runs.
@export var start_delay := 0.8

var _script: Dictionary = {}
var _check_tween: Tween


func _ready() -> void:
	_script = load_script(script_path)
	if _script.is_empty():
		return
	SaveGame.payload_applied.connect(_on_payload_applied)
	_schedule_check()


func _exit_tree() -> void:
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
	_check_tween = create_tween()
	_check_tween.tween_interval(start_delay)
	_check_tween.tween_callback(_check)


func _check() -> void:
	if not should_play():
		return
	var director := get_node_or_null(director_path)
	if director == null or bool(director.call("is_playing")):
		return
	director.call("play", _script.duplicate(true))
