extends Area2D

@export var scene_id := "arena"
@export var checkpoint_id := "arena-checkpoint"


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	var fallback_spawn: Vector2 = GrayboxConfig.SAFE_SPAWNS.get(
		scene_id,
		GrayboxConfig.SAFE_SPAWNS["arena"],
	)
	var checkpoint_position: Vector2 = GrayboxConfig.SAFE_CHECKPOINTS.get(
		checkpoint_id,
		fallback_spawn,
	)
	var candidate := RunState.build_safe_boundary_candidate(
		scene_id,
		checkpoint_id,
		checkpoint_position,
		false,
	)
	SaveService.commit_safe_boundary(candidate)
