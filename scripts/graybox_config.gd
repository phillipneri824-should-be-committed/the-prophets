class_name GrayboxConfig
extends RefCounted

const VIEWPORT_SIZE := Vector2i(640, 360)
const WORLD_TILE := 32.0
const STARTING_HP := 8
const PLAYER_HIT_DAMAGE := 1
const POST_HIT_PROTECTION_SECONDS := 1.5
const PUZZLE_SWITCH_COUNT := 3
const HINT_THRESHOLDS_SECONDS := [30.0, 60.0, 90.0]

const TOP_DOWN_SPEED := 112.0
const SIDE_SCROLL_SPEED := 120.0
const SIDE_SCROLL_JUMP_VELOCITY := -248.0
const SIDE_SCROLL_GRAVITY := 640.0
const ATTACK_DAMAGE := 1
const ATTACK_COOLDOWN_SECONDS := 0.16
const ATTACK_DURATION_SECONDS := 0.14

const TOWN_SCENE := "res://scenes/graybox/top_down_town.tscn"
const ARENA_SCENE := "res://scenes/graybox/side_scroll_arena.tscn"
const COMPLETION_SCENE := "res://scenes/graybox/campaign_complete.tscn"
const GATH_HEPHER_SCENE := "res://scenes/campaigns/jonah/gath_hepher.tscn"
const OVERWORLD_SCENE := "res://scenes/campaigns/jonah/overworld.tscn"

const SAFE_SPAWNS := {
	"town": Vector2(96, 272),
	"arena": Vector2(96, 288),
	"complete": Vector2(320, 180),
	"gath_hepher": Vector2(256, 272),
	"overworld": Vector2(360, 180),
}

const SAFE_SAVE_POSITIONS := {
	"town": [Vector2(96, 272)],
	"arena": [Vector2(96, 288), Vector2(272, 288)],
	"complete": [Vector2(320, 180)],
	"gath_hepher": [Vector2(256, 272)],
	"overworld": [Vector2(360, 180)],
}

const SAFE_CHECKPOINTS := {
	"arena-checkpoint": Vector2(272, 288),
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
		_:
			return ""


static func is_safe_save_position(scene_id: String, position: Vector2) -> bool:
	for safe_position in SAFE_SAVE_POSITIONS.get(scene_id, []):
		if (safe_position as Vector2).is_equal_approx(position):
			return true
	return false
