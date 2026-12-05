extends Node2D

## The squashed Near East overworld (story 5.1). World/Map paints the terrain from
## res://data/near_east and builds every site from the registry, res://data/sites.json (story 5.2):
## every site gets a portal, and none is ever locked (story 5.4). The gate arrow follows guidance's
## active gate (SaveGame.active_gate_id). The map key opens WholeMapView (story 5.3).
## See WorldMap, SiteRegistry and docs/world-map.md.
## Top-down plane: the player walks eight directions (see player.gd top_down).
## Plays the overworld theme on the Music autoload while this scene is up; it fades out on leaving.

const MUSIC := preload("res://audio/music/the-prophets-overworld.ogg")


static func default_spawn() -> Vector2:
	return WorldMap.return_spawn("joppa")


func _ready() -> void:
	Music.play(MUSIC)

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

	SaveGame.guidance_changed.connect(point_gate_arrow)
	point_gate_arrow()

	# A queued chapter clear (story 6.4) makes this arrival's one write the chapter-clear autosave.
	if not SaveGame.try_chapter_clear(player):
		SaveGame.try_entry_autosave(player)


func _exit_tree() -> void:
	Music.stop()


## The active gate's site node (World/Map/Sites/<PascalId>), or null.
func active_gate_node() -> Node2D:
	var map := get_node_or_null("World/Map")
	if map == null or not map.has_method("site_node"):
		return null
	return map.call("site_node", SaveGame.active_gate_id()) as Node2D


func point_gate_arrow() -> void:
	var hud := get_node_or_null("GateArrowHud")
	if hud != null and hud.has_method("set_gate_target"):
		hud.call("set_gate_target", active_gate_node())


## Called by SaveGame after a save is applied here: saves from before this map (no
## "overworld_map" key, or an older one) are re-homed to Joppa, and any position that now falls
## in blocked terrain moves to the nearest open ground (R6).
func adjust_loaded_position(pos: Vector2, data: Dictionary) -> Vector2:
	if int(data.get("overworld_map", 1)) < WorldMap.VERSION:
		return default_spawn()
	return WorldMap.safe_position(pos)
