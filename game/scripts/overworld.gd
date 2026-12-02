extends Node2D

## Pilgrimage overworld: Joppa (coast, west) ↔ Jerusalem (inland, east).
## Top-down plane: the player walks eight directions (see player.gd top_down).

const DEFAULT_SPAWN := Vector2(640, 1000)


func _ready() -> void:
	var player := $Player as CharacterBody2D
	if player == null:
		push_error("Overworld: missing Player")
		return

	var spawn: Variant = SaveGame.consume_pending_overworld_spawn()
	if spawn is Vector2:
		player.global_position = spawn as Vector2
	else:
		player.global_position = DEFAULT_SPAWN

	SaveGame.initialize_start_checkpoint(player.global_position, "overworld")

	var gate := $World/Gates/JerusalemMarker as Node2D
	var hud := $GateArrowHud
	if hud != null and hud.has_method("set_gate_target"):
		hud.call("set_gate_target", gate)

	SaveGame.try_entry_autosave(player)