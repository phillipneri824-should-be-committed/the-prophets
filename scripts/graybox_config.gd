class_name GrayboxConfig
extends RefCounted

const VIEWPORT_SIZE := Vector2i(640, 360)
const WORLD_TILE := 16.0
const STARTING_HP := 8
const PLAYER_HIT_DAMAGE := 1
const POST_HIT_PROTECTION_SECONDS := 1.5
const PUZZLE_SWITCH_COUNT := 3
const HINT_THRESHOLDS_SECONDS := [30.0, 60.0, 90.0]

## Feel values from the 16 px prototype (art pixels per second), playtested at this scale
## (docs/art-standards.md, player.gd MOVE_SPEED / JUMP_VELOCITY / ATTACK_DURATION).
const TOP_DOWN_SPEED := 110.0
const SIDE_SCROLL_SPEED := 110.0
const SIDE_SCROLL_JUMP_VELOCITY := -210.0
const SIDE_SCROLL_GRAVITY := 490.0
const ATTACK_DAMAGE := 1
const ATTACK_COOLDOWN_SECONDS := 0.16
const ATTACK_DURATION_SECONDS := 0.2
const ATTACK_STARTUP_SECONDS := 0.20
const ATTACK_ACTIVE_SECONDS := 0.18
const ATTACK_RECOVERY_SECONDS := 0.22
const ATTACK_REACH_PX := 24.0
const DEMON_WARNING_MIN_SECONDS := 0.60
const DEMON_WARNING_MAX_SECONDS := 0.80
const DEMON_WARNING_SECONDS := 0.70
const DEMON_ACTIVE_SECONDS := 0.18
const DEMON_COOLDOWN_SECONDS := 0.80

## Storm waves (E3-S02): wave 1 Demons have 1 HP, waves 2 and 3 have 2 HP (D3). Spawns sit on the
## sea-side (right) rail, never behind Jonah's start. Spawns stay clear of the forecastle
## footprint (x 800..848, ship_deck.tscn), so no Demon stands under the raised bow.
const STORM_WAVES := [
	{"hp": 1, "spawn_x": [640.0, 736.0]},
	{"hp": 2, "spawn_x": [600.0, 688.0, 776.0]},
	{"hp": 2, "spawn_x": [552.0, 624.0, 696.0, 768.0]},
]
const STORM_RESTORE_GRACE_SECONDS := 2.0
const STORM_CHECKPOINT_IDS := {
	1: "ship_deck-cp1",
	2: "ship_deck-cp2",
	3: "ship_deck-cp3",
}

const TOWN_SCENE := "res://scenes/graybox/top_down_town.tscn"
const ARENA_SCENE := "res://scenes/graybox/side_scroll_arena.tscn"
const COMPLETION_SCENE := "res://scenes/graybox/campaign_complete.tscn"
const GATH_HEPHER_SCENE := "res://scenes/campaigns/jonah/gath_hepher.tscn"
## Gath-hepher village footprint in px (spec-gath-hepher-village-layout): 60 x 34 cells.
const GATH_HEPHER_BOUNDS := Vector2i(960, 544)
const OVERWORLD_SCENE := "res://scenes/campaigns/jonah/overworld.tscn"
const BLANK_SITE_SCENE := "res://scenes/graybox/blank_site.tscn"
const JOPPA_SCENE := "res://scenes/campaigns/jonah/joppa.tscn"
const SHIP_DECK_SCENE := "res://scenes/campaigns/jonah/ship_deck.tscn"
const GREAT_FISH_SCENE := "res://scenes/campaigns/jonah/great_fish.tscn"
const SHIP_DECK_BOUNDS := Vector2i(864, 360)
## The Near East map in pixels (384 x 340 tiles of 16 px; assets/terrain/near_east/map.json).
const OVERWORLD_BOUNDS := Vector2(6144, 5440)

const SAFE_SPAWNS := {
	"town": Vector2(96, 272),
	"arena": Vector2(96, 288),
	"complete": Vector2(320, 180),
	"gath_hepher": Vector2(256, 272),
	# Joppa's return spawn on the Near East map (WorldMap.return_spawn("joppa")).
	"overworld": Vector2(1664, 3724),
	"blank_site": Vector2(320, 300),
	"joppa": Vector2(320, 300),
	"ship_deck": Vector2(224, 288),
	"great_fish": Vector2(320, 300),
}

const SAFE_SAVE_POSITIONS := {
	"town": [Vector2(96, 272)],
	"arena": [Vector2(96, 288), Vector2(272, 288)],
	"complete": [Vector2(320, 180)],
	"gath_hepher": [Vector2(256, 272)],
	# The overworld accepts any site's return spawn (WorldMap.is_site_spawn), not a fixed list.
	"overworld": [],
	"blank_site": [Vector2(320, 300)],
	"joppa": [Vector2(320, 300)],
	"ship_deck": [
		Vector2(224, 288),
		Vector2(384, 288),
		Vector2(544, 288),
		Vector2(688, 288),
	],
	"great_fish": [Vector2(320, 300)],
}

const SAFE_CHECKPOINTS := {
	"arena-checkpoint": Vector2(272, 288),
	"ship_deck-cp0": Vector2(224, 288),
	"ship_deck-cp1": Vector2(384, 288),
	"ship_deck-cp2": Vector2(544, 288),
	"ship_deck-cp3": Vector2(688, 288),
}


static func scene_path(scene_id: String) -> String:
	match scene_id:
		"town":
			return TOWN_SCENE
		"arena":
			return ARENA_SCENE
		"complete":
			return COMPLETION_SCENE
		"gath_hepher":
			return GATH_HEPHER_SCENE
		"overworld":
			return OVERWORLD_SCENE
		"blank_site":
			return BLANK_SITE_SCENE
		"joppa":
			return JOPPA_SCENE
		"ship_deck":
			return SHIP_DECK_SCENE
		"great_fish":
			return GREAT_FISH_SCENE
		_:
			return ""


static func scene_id_from_path(path: String) -> String:
	match path:
		TOWN_SCENE:
			return "town"
		ARENA_SCENE:
			return "arena"
		COMPLETION_SCENE:
			return "complete"
		GATH_HEPHER_SCENE:
			return "gath_hepher"
		OVERWORLD_SCENE:
			return "overworld"
		BLANK_SITE_SCENE:
			return "blank_site"
		JOPPA_SCENE:
			return "joppa"
		SHIP_DECK_SCENE:
			return "ship_deck"
		GREAT_FISH_SCENE:
			return "great_fish"
		_:
			return ""


## The playable boundary for a scene's saved positions: the viewport, or the whole Near East map.
static func world_bounds(scene_id: String) -> Rect2:
	if scene_id == "overworld":
		return Rect2(Vector2.ZERO, OVERWORLD_BOUNDS)
	if scene_id == "gath_hepher":
		return Rect2(Vector2.ZERO, Vector2(GATH_HEPHER_BOUNDS))
	if scene_id == "ship_deck":
		return Rect2(Vector2.ZERO, Vector2(SHIP_DECK_BOUNDS))
	return Rect2(Vector2.ZERO, Vector2(VIEWPORT_SIZE))


static func is_safe_save_position(scene_id: String, position: Vector2) -> bool:
	if scene_id == "overworld":
		return WorldMap.is_site_spawn(position)
	for safe_position in SAFE_SAVE_POSITIONS.get(scene_id, []):
		if (safe_position as Vector2).is_equal_approx(position):
			return true
	return false
