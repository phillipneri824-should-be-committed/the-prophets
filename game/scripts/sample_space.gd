extends Node2D


func _ready() -> void:
	var player := $Player as CharacterBody2D
	if player:
		SaveGame.initialize_start_checkpoint(player.global_position)