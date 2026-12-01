extends Area2D

## Reusable exit: body enter loads an exported target scene.

@export_file("*.tscn") var target_scene: String = ""
## Before scene change, ask the destination to write autosave after load (mid-session travel).
@export var request_arrival_autosave: bool = false
## When leaving a town for the overworld, spawn the player here on the map (slight offset from marker).
@export var pending_overworld_spawn: Vector2 = Vector2.ZERO
@export var use_pending_overworld_spawn: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body == null or body.name != "Player":
		return
	if not (body is CharacterBody2D):
		return
	_travel()


func _travel() -> void:
	# change_scene during body_entered (physics callback) is unsafe; defer it.
	call_deferred("_travel_deferred")


func _travel_deferred() -> void:
	if target_scene.is_empty():
		push_error("ScenePortal: target_scene is empty")
		return
	if not ResourceLoader.exists(target_scene):
		push_error("ScenePortal: missing target scene %s" % target_scene)
		return
	if not is_inside_tree():
		return
	var tree := get_tree()
	if tree == null:
		return
	if request_arrival_autosave:
		SaveGame.request_arrival_autosave()
	if use_pending_overworld_spawn:
		SaveGame.set_pending_overworld_spawn(pending_overworld_spawn)
	var err := tree.change_scene_to_file(target_scene)
	if err != OK:
		if request_arrival_autosave:
			SaveGame.consume_arrival_autosave_request()
		if use_pending_overworld_spawn:
			SaveGame.consume_pending_overworld_spawn()
		push_error(
			"ScenePortal: change_scene_to_file failed (%s) for %s"
			% [error_string(err), target_scene]
		)

