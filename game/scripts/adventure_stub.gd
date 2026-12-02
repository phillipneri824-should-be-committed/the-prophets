extends Node2D

## Minimal next-adventure stand-in (not sample_space / not product identity).


func _ready() -> void:
	var player := $Player as CharacterBody2D
	if player:
		SaveGame.initialize_start_checkpoint(player.global_position)
		if SaveGame.is_speed_blessing() and player.has_method("apply_speed_blessing"):
			player.apply_speed_blessing()
