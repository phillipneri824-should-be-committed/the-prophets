extends Area2D

@export var checkpoint_id := "arena-checkpoint"


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	var checkpoint_position: Vector2 = GrayboxConfig.SAFE_CHECKPOINTS.get(
		checkpoint_id,
		GrayboxConfig.SAFE_SPAWNS["arena"],
	)
	var save := RunState.set_safe_boundary(
		"arena",
		checkpoint_id,
		checkpoint_position,
		false,
	)
	SaveService.write_safe(save)
