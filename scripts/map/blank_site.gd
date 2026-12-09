extends Node2D

## The shared blank place (story 5.4; ported from the prototype's blank_site): every Near East site
## without a place of its own opens here. It names itself from the site the player came from
## (durable site), and its exit walks back onto the map at that site's return spawn.

@onready var exit_portal: Area2D = $ExitPortal
@onready var name_label: Label = $NameLabel


func _ready() -> void:
	var site := str(RunState.durable.get("site", ""))
	if not SiteRegistry.has_site(site):
		site = ""
	name_label.text = SiteRegistry.display_name(site) if not site.is_empty() else "Open ground"
	# The map picks the player up where that site's return lands (WorldMap.is_site_spawn).
	var home := WorldMap.return_spawn(site if not site.is_empty() else "joppa")
	exit_portal.set("target_spawn", home)
