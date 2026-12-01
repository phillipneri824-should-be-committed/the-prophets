extends Area2D

## Reusable exit: body enter loads an exported target scene.

@export_file("*.tscn") var target_scene: String = ""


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
	var tree := get_tree()
	if tree == null:
		return
	var err := tree.change_scene_to_file(target_scene)
	if err != OK:
		push_error(
			"ScenePortal: change_scene_to_file failed (%s) for %s"
			% [error_string(err), target_scene]
		)

