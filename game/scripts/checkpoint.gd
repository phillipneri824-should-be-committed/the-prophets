extends Area2D

@export var checkpoint_id: String = "checkpoint"
## Feet-on-surface respawn point (global); defaults to area center + offset.
@export var respawn_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func respawn_position() -> Vector2:
	return global_position + respawn_offset


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.name == "Player":
		SaveGame.set_checkpoint(checkpoint_id, respawn_position())