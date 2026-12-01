extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.name == "Player":
		if body.has_method("soft_fail_respawn"):
			body.soft_fail_respawn()
		else:
			SaveGame.respawn_player(body)