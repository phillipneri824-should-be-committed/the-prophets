extends Node2D

## Bare playable deck delivered by story 7.1. Story 7.2 will replace the unfinished hand-off with
## a first-safe-footing save once Jonah reaches it.


func _ready() -> void:
	var player := $Player as CharacterBody2D
	SaveGame.initialize_start_checkpoint(player.global_position, "ship_deck")
	SaveGame.consume_entry_autosave_suppress()
	SaveGame.consume_arrival_autosave_request()
	if SaveGame.is_speed_blessing() and player.has_method("apply_speed_blessing"):
		player.apply_speed_blessing()
	var note: Variant = SaveGame.consume_boarding_save_note()
	if note is bool:
		($SaveNote as Node).call("show_note", note)
