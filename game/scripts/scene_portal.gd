extends Area2D

## Reusable exit: body enter loads an exported target scene.

@export_file("*.tscn") var target_scene: String = ""
## Before scene change, ask the destination to write autosave after load (mid-session travel).
@export var request_arrival_autosave: bool = false
## When leaving a town for the overworld, spawn the player here on the map (slight offset from marker).
@export var pending_overworld_spawn: Vector2 = Vector2.ZERO
@export var use_pending_overworld_spawn: bool = false
## Ignore overlaps briefly after the scene loads so spawn-on-portal does not bounce immediately.
@export var arm_delay_sec: float = 0.35
## Overworld site this portal enters (story 5.2): marked visited before travel, so the arrival
## autosave in the town already records it. Also made SaveGame's current site (story 5.4), so the
## shared blank place knows which site it is.
@export var site_id: String = ""

var _armed := false
var _travel_queued := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_armed = arm_delay_sec <= 0.0
	if not _armed:
		get_tree().create_timer(arm_delay_sec).timeout.connect(_arm)


func _arm() -> void:
	_armed = true
	# A story-specific host may temporarily disable this generic portal at the same location.
	if not monitoring:
		return
	# Catch players who spawned overlapping while we were disarmed.
	for body in get_overlapping_bodies():
		_on_body_entered(body)


func _on_body_entered(body: Node2D) -> void:
	if not _armed or _travel_queued:
		return
	if body == null or body.name != "Player":
		return
	if not (body is CharacterBody2D):
		return
	_travel()


func _travel() -> void:
	# change_scene during body_entered (physics callback) is unsafe; defer it.
	_travel_queued = true
	call_deferred("_travel_deferred")


func _travel_deferred() -> void:
	if target_scene.is_empty():
		_travel_queued = false
		push_error("ScenePortal: target_scene is empty")
		return
	if not ResourceLoader.exists(target_scene):
		_travel_queued = false
		push_error("ScenePortal: missing target scene %s" % target_scene)
		return
	if not is_inside_tree():
		_travel_queued = false
		return
	var tree := get_tree()
	if tree == null:
		_travel_queued = false
		return
	if not site_id.is_empty():
		SaveGame.mark_site_visited(site_id)
		SaveGame.set_current_site(site_id)
	if request_arrival_autosave:
		SaveGame.request_arrival_autosave()
	if use_pending_overworld_spawn:
		SaveGame.set_pending_overworld_spawn(pending_overworld_spawn)
	var err := tree.change_scene_to_file(target_scene)
	if err != OK:
		_travel_queued = false
		if request_arrival_autosave:
			SaveGame.consume_arrival_autosave_request()
		if use_pending_overworld_spawn:
			SaveGame.consume_pending_overworld_spawn()
		push_error(
			"ScenePortal: change_scene_to_file failed (%s) for %s"
			% [error_string(err), target_scene]
		)

