extends Node2D

## Town hub instance (Joppa / Jerusalem / Gath-hepher): entry uses travel handoff autosave.

@export var town_id: String = "encampment"


## Tent canvas per town (regions in art/props/tent.png): Joppa favours the striped harbor canvas,
## Jerusalem the brown highland canvas.
const TENT_BROWN := Rect2(0, 0, 48, 32)
const TENT_STRIPED := Rect2(48, 0, 48, 32)

## Quiet towns (story 6.1): Jonah's home town Gath-hepher keeps the hub layout (tiles, tents,
## campfire, crate, signs, the west gate to the map) but has no Harbor Friend, odd job,
## blessing or east adventure exit.
const QUIET_TOWNS := ["gath_hepher"]
const QUIET_REMOVED := [
	"World/HarborFriend",
	"World/AdventureExit",
	"World/ExitLandmark",
	"World/SupplyCrate/InteractZone",
	"HubOddJob",
	"OddJobHud",
	"HubUpgrade",
	"UpgradeHud",
]


## Every town plays the town loop on the Music autoload; it crossfades with the overworld theme.
const MUSIC := preload("res://audio/music/generic-town.ogg")


func _ready() -> void:
	Music.play(MUSIC)
	_apply_signage()
	_apply_town_look()
	_apply_overworld_return_portal()
	if is_quiet():
		_make_quiet()
	else:
		_wire_odd_job()
		_wire_upgrade()
	var player := $Player as CharacterBody2D
	if player == null:
		push_error("HubTown: missing Player")
		return
	SaveGame.initialize_start_checkpoint(player.global_position, town_id)
	SaveGame.try_entry_autosave(player)


func _exit_tree() -> void:
	Music.stop()


func is_quiet() -> bool:
	return town_id in QUIET_TOWNS


## Take the busy hub pieces out of a quiet town. Removed at once (not only queued), so nothing that
## looks them up later (pause menu, tests) finds them.
func _make_quiet() -> void:
	for path in QUIET_REMOVED:
		var node := get_node_or_null(path)
		if node == null:
			continue
		node.get_parent().remove_child(node)
		node.queue_free()


func _wire_odd_job() -> void:
	var odd_job := get_node_or_null("HubOddJob")
	var ui := get_node_or_null("DialogueUI")
	if odd_job == null:
		push_error("HubTown: missing HubOddJob")
	if ui == null:
		push_error("HubTown: missing DialogueUI")
	if odd_job == null or ui == null:
		return
	if ui.has_signal("choice_action") and not ui.choice_action.is_connected(odd_job.handle_dialogue_action):
		ui.choice_action.connect(odd_job.handle_dialogue_action)


func _wire_upgrade() -> void:
	var upgrade := get_node_or_null("HubUpgrade")
	var ui := get_node_or_null("DialogueUI")
	if upgrade == null:
		push_error("HubTown: missing HubUpgrade")
	if upgrade == null or ui == null:
		return
	# The Harbor Friend offers the blessing in conversation (story 6.2).
	if ui.has_signal("choice_action") and not ui.choice_action.is_connected(upgrade.handle_dialogue_action):
		ui.choice_action.connect(upgrade.handle_dialogue_action)



func _apply_signage() -> void:
	var sign := $World/HubSign as Label
	var sub := $World/HubSubSign as Label
	if sign == null:
		return
	match town_id:
		"joppa":
			sign.text = "Joppa"
			if sub != null:
				sub.text = "Coast — harbor and market"
		"jerusalem":
			sign.text = "Jerusalem"
			if sub != null:
				sub.text = "Highlands — the holy city"
		"gath_hepher":
			sign.text = "Gath-hepher"
			if sub != null:
				sub.text = "Galilee hills — Jonah's home"
		_:
			sign.text = "Encampment"
			if sub != null:
				sub.text = "Between chapters — rest, then go on"


## Light per-town differences (R4): tent canvas here; ground and street come from Tiles.
func _apply_town_look() -> void:
	var striped_first := town_id == "joppa"
	for tent_name in ["TentA", "TentB", "TentC"]:
		var sprite := get_node_or_null("World/%s/Sprite" % tent_name) as Sprite2D
		if sprite == null:
			continue
		var middle: bool = tent_name == "TentB"
		sprite.region_rect = TENT_STRIPED if striped_first != middle else TENT_BROWN


func _apply_overworld_return_portal() -> void:
	var portal := $World/OverworldExit
	if portal == null:
		return
	portal.set("use_pending_overworld_spawn", true)
	portal.set("pending_overworld_spawn", _overworld_spawn_for_town())
	portal.set("request_arrival_autosave", true)


## Return spawn on the Near East overworld: open ground just outside the town's site (story 5.1).
func _overworld_spawn_for_town() -> Vector2:
	if SiteRegistry.has_site(town_id):
		return WorldMap.return_spawn(town_id)
	return WorldMap.return_spawn("joppa")