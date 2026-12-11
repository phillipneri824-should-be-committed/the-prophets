extends Area2D

@export var target_scene: String = "arena"
@export var label_text := "ARENA"


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		TransitionService.request(target_scene)
