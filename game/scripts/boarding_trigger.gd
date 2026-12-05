extends Area2D

const StoryTriggerScript := preload("res://scripts/story_trigger.gd")

## Joppa dock hand-off (story 7.1). It owns only the ship approach, leaving the town's normal
## adventure portal usable before the call is clear. The hand-off autosave names ship_and_storm
## but still points at Joppa without boarding_committed, so Continue replays the talk from step one.

@export_file("*.json") var script_path := "res://data/scenes/jonah_boarding.json"
@export var director_path: NodePath = ^"../StoryScene"
@export var player_path: NodePath = ^"../Player"
@export var adventure_portal_path: NodePath = ^"../World/AdventureExit"
@export var deck_scene: String = "res://scenes/ship_deck.tscn"

var _script: Dictionary = {}
var _director: Node = null
var _starting := false
var _boarding := false


func _ready() -> void:
	_script = StoryTriggerScript.load_script(script_path)
	_director = get_node_or_null(director_path)
	body_entered.connect(_on_body_entered)
	SaveGame.payload_applied.connect(_on_payload_applied)
	if _director != null and _director.has_signal("finished"):
		_director.finished.connect(_on_scene_finished)
	_refresh_portal()


func _exit_tree() -> void:
	if SaveGame.payload_applied.is_connected(_on_payload_applied):
		SaveGame.payload_applied.disconnect(_on_payload_applied)


static func _is_player(body: Node) -> bool:
	return body is CharacterBody2D and body.name == "Player"


func is_boarding() -> bool:
	return _boarding


func scene_script() -> Dictionary:
	return _script.duplicate(true)


## Cleared call + eligible chapter + no committed boarding. The replay save has ship_and_storm
## and an unset flag; a normal the_call arrival starts the same script only at the dock.
func should_play() -> bool:
	if _script.is_empty() or not SaveGame.is_chapter_cleared("the_call"):
		return false
	var campaign := SaveGame.campaign()
	var chapter := str(campaign.get("chapter", ""))
	if chapter != "the_call" and chapter != "ship_and_storm":
		return false
	return not bool(SaveGame.campaign_flag(SaveGame.BOARDING_COMMITTED, false))


func _on_body_entered(body: Node2D) -> void:
	if _is_player(body):
		_start()


func _on_payload_applied() -> void:
	if _director != null and bool(_director.call("is_playing")):
		_director.call("abort")
	_starting = false
	_refresh_portal()
	call_deferred("_start_if_player_overlaps")


func _start_if_player_overlaps() -> void:
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	for body in get_overlapping_bodies():
		if _is_player(body):
			_start()
			return


func _start() -> void:
	if _starting or _boarding or not should_play():
		return
	if _director == null or bool(_director.call("is_playing")):
		return
	_starting = true
	_boarding = true
	_refresh_portal()
	_director.call("play", _script.duplicate(true))
	_starting = false
	if not bool(_director.call("is_playing")):
		_boarding = false
		_refresh_portal()


func _on_scene_finished() -> void:
	if not _boarding:
		return
	_boarding = false
	_complete_handoff()


func _complete_handoff() -> void:
	SaveGame.set_campaign_chapter("ship_and_storm")
	# Discard a stale marker from an older/corrupt save before writing the replayable state.
	SaveGame.clear_campaign_flag(SaveGame.BOARDING_COMMITTED)
	var player := get_node_or_null(player_path) as CharacterBody2D
	var ok := player != null and SaveGame.autosave(player)
	SaveGame.report_boarding_save(ok)
	if player == null:
		push_error("BoardingTrigger: missing Player (continuing to deck)")
	elif not ok:
		push_error("BoardingTrigger: hand-off autosave failed (play continues)")
	SaveGame.set_campaign_flag(SaveGame.BOARDING_COMMITTED, true)
	SaveGame.set_unfinished_boarding_handoff(true)
	get_tree().change_scene_to_file(deck_scene)


func _refresh_portal() -> void:
	var portal := get_node_or_null(adventure_portal_path) as Area2D
	if portal != null:
		portal.monitoring = not should_play()
