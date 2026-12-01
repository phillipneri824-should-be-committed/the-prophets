extends Area2D

@export var checkpoint_id: String = "checkpoint"


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.name == "Player":
		SaveGame.set_checkpoint(checkpoint_id, global_position)