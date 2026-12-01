extends Node2D

## Between-chapters hub: entry completes with quit/autosave path write.


func _ready() -> void:
	var player := $Player as CharacterBody2D
	if player == null:
		push_error("HubTown: missing Player")
		return
	SaveGame.initialize_start_checkpoint(player.global_position)
	if SaveGame.consume_entry_autosave_suppress():
		return
	# Cold boot must not clobber an existing quit autosave before Continue.
	if SaveGame.has_autosave():
		return
	if not SaveGame.autosave(player):
		push_error("HubTown: hub-entry autosave failed (continuing without crash)")

