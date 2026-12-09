extends Area2D

## Reusable exit: a player stepping in loads a registered scene through TransitionService. Used by
## every overworld site (story 2.3) and by the shared blank place's exit back to the map.

## Registered scene id to load (GrayboxConfig.scene_path), e.g. "gath_hepher" or "overworld".
@export var target_scene_id: String = ""
## Where the player stands on arrival; ZERO uses the destination's safe spawn.
@export var target_spawn: Vector2 = Vector2.ZERO
## Map site this portal enters: recorded as the current, visited site before travel, so the
## arrival save and the shared blank place both know which site it is.
@export var site_id: String = ""
## Ignore overlaps briefly after the scene loads so an arrival on a portal does not bounce.
@export var arm_delay_sec: float = 0.35

var _armed := false
var _travel_queued := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_armed = arm_delay_sec <= 0.0
	if not _armed:
		get_tree().create_timer(arm_delay_sec).timeout.connect(_arm)


func _arm() -> void:
	_armed = true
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
	# Scene changes are unsafe inside a physics callback; defer them.
	_travel_queued = true
	call_deferred("_travel_deferred")


func _travel_deferred() -> void:
	_travel_queued = false
	if target_scene_id.is_empty() or GrayboxConfig.scene_path(target_scene_id).is_empty():
		push_error("ScenePortal: unknown target scene '%s'" % target_scene_id)
		return
	if not is_inside_tree() or TransitionService.is_transitioning():
		return
	if not site_id.is_empty():
		RunState.set_site(site_id)
	TransitionService.request(target_scene_id, target_spawn, true)
