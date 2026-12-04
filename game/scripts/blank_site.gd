extends Node2D

## The shared blank place (story 5.4): every overworld site without a scene of its own opens this.
## It is plain, empty and walkable: the site's name, a fence, and an exit back to the map beside
## that site's marker. No people, props or story; the Jonah epics replace it per site by adding a
## `scene` to the registry row.
##
## Which site it is comes from SaveGame.current_site(): the site portal sets it before travel, and
## Continue / slot load set it before the scene change. An unknown or missing id reads "Somewhere"
## and the exit returns to Joppa.

const UNKNOWN_NAME := "Somewhere"
const FALLBACK_SITE := "joppa"

var _site_id := ""


func _ready() -> void:
	_site_id = SaveGame.current_site()
	if not SiteRegistry.has_site(_site_id):
		_site_id = ""
	var label := get_node_or_null("World/SiteName") as Label
	if label != null:
		label.text = site_name()
	_apply_overworld_return_portal()
	var player := get_node_or_null("Player") as CharacterBody2D
	if player == null:
		push_error("BlankSite: missing Player")
		return
	SaveGame.initialize_start_checkpoint(player.global_position, _checkpoint_id())
	SaveGame.try_entry_autosave(player)


## Registry id of the site this place stands for, or "" when unknown.
func site_id() -> String:
	return _site_id


func site_name() -> String:
	return SiteRegistry.display_name(_site_id) if not _site_id.is_empty() else UNKNOWN_NAME


## Where the exit puts the player on the overworld: open ground beside the site's marker.
func return_spawn() -> Vector2:
	return WorldMap.return_spawn(_site_id if not _site_id.is_empty() else FALLBACK_SITE)


func _checkpoint_id() -> String:
	return _site_id if not _site_id.is_empty() else "blank_site"


func _apply_overworld_return_portal() -> void:
	var portal := get_node_or_null("World/OverworldExit")
	if portal == null:
		push_error("BlankSite: missing World/OverworldExit")
		return
	portal.set("use_pending_overworld_spawn", true)
	portal.set("pending_overworld_spawn", return_spawn())
	portal.set("request_arrival_autosave", true)
