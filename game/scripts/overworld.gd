extends Node2D

## The squashed Near East overworld (story 5.1). World/Map paints the terrain and sites from
## res://data/near_east (see WorldMap and docs/world-map.md). Joppa and Jerusalem are enterable;
## the other sites are labels and markers until the site registry (story 5.2).
## Top-down plane: the player walks eight directions (see player.gd top_down).


static func default_spawn() -> Vector2:
	return WorldMap.return_spawn("joppa")


func _ready() -> void:
	var player := $Player as CharacterBody2D
	if player == null:
		push_error("Overworld: missing Player")
		return

	var spawn: Variant = SaveGame.consume_pending_overworld_spawn()
	if spawn is Vector2:
		player.global_position = WorldMap.safe_position(spawn as Vector2)
	else:
		player.global_position = default_spawn()

	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		var b := WorldMap.bounds_px()
		camera.limit_left = int(b.position.x)
		camera.limit_top = int(b.position.y)
		camera.limit_right = int(b.end.x)
		camera.limit_bottom = int(b.end.y)

	SaveGame.initialize_start_checkpoint(player.global_position, "overworld")

	var gate := $World/Gates/JerusalemMarker as Node2D
	var hud := $GateArrowHud
	if hud != null and hud.has_method("set_gate_target"):
		hud.call("set_gate_target", gate)

	SaveGame.try_entry_autosave(player)


## Called by SaveGame after a save is applied here: saves from before this map (no
## "overworld_map" key, or an older one) are re-homed to Joppa, and any position that now falls
## in blocked terrain moves to the nearest open ground (R6).
func adjust_loaded_position(pos: Vector2, data: Dictionary) -> Vector2:
	if int(data.get("overworld_map", 1)) < WorldMap.VERSION:
		return default_spawn()
	return WorldMap.safe_position(pos)
