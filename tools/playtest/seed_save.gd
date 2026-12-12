extends SceneTree

## Headless seed of one Continue-ready playtest slot.
## Usage:
##   Godot --headless --path . --script res://tools/playtest/seed_save.gd -- --preset ship-storm
##   Godot --headless --path . --script res://tools/playtest/seed_save.gd -- --list
## Options after -- :
##   --preset <id>   required unless --list
##   --slot <1-5>    default 1
##   --name <label>  default Playtest
##   --wipe          wipe all slots before seeding (default on)
##   --no-wipe       keep other slots; replace only the target slot
##
## Note: as the main --script, autoload globals are not compile-time identifiers.
## Resolve them from /root at runtime.

const PRESETS := {
	"gath-start": {
		"campaign_id": "jonah",
		"scene_id": "gath_hepher",
		"checkpoint_id": "gath_hepher-arrival",
		"chapter": "the_call",
		"site": "gath_hepher",
		"flags": [],
		"blurb": "Gath-Hepher hub at campaign start.",
	},
	"joppa": {
		"campaign_id": "jonah",
		"scene_id": "joppa",
		"checkpoint_id": "joppa-arrival",
		"chapter": "the_call",
		"site": "joppa",
		"flags": [],
		"spawn": Vector2(320, 300),
		"blurb": "Joppa harbor before boarding.",
	},
	"ship-framing": {
		"campaign_id": "jonah",
		"scene_id": "ship_deck",
		"checkpoint_id": "ship_deck-cp0",
		"chapter": "ship_storm",
		"site": "ship_deck",
		"flags": [],
		"blurb": "Storm deck at CP0; framing dialogue still plays.",
	},
	"ship-storm": {
		"campaign_id": "jonah",
		"scene_id": "ship_deck",
		"checkpoint_id": "ship_deck-cp0",
		"chapter": "ship_storm",
		"site": "ship_deck",
		"flags": ["ship.storm_framed"],
		"blurb": "Storm deck at CP0 with framing done — free to walk/climb/fight feel.",
	},
	"ship-after-rescue": {
		"campaign_id": "jonah",
		"scene_id": "ship_deck",
		"checkpoint_id": "ship_deck-cp1",
		"chapter": "ship_storm",
		"site": "ship_deck",
		"flags": ["ship.storm_framed", "ship.rescue_done"],
		"blurb": "Storm deck at CP1 after wave 1 / rescue.",
	},
	"ship-late": {
		"campaign_id": "jonah",
		"scene_id": "ship_deck",
		"checkpoint_id": "ship_deck-cp2",
		"chapter": "ship_storm",
		"site": "ship_deck",
		"flags": ["ship.storm_framed", "ship.rescue_done"],
		"blurb": "Storm deck at CP2 mid-storm.",
	},
	"ship-climax": {
		"campaign_id": "jonah",
		"scene_id": "ship_deck",
		"checkpoint_id": "ship_deck-cp3",
		"chapter": "ship_storm",
		"site": "ship_deck",
		"flags": ["ship.storm_framed", "ship.rescue_done", "ship.cp3_reached"],
		"blurb": "Storm deck at CP3 — overboard climax ready.",
	},
}


func _initialize() -> void:
	var args := _parse_args(OS.get_cmdline_user_args())
	if bool(args.get("list", false)):
		_print_presets()
		quit(0)
		return
	var preset_id := str(args.get("preset", ""))
	if preset_id.is_empty() or not PRESETS.has(preset_id):
		push_error("Need a known --preset. Pass --list to see them.")
		quit(1)
		return

	var save_service: Node = root.get_node("SaveService")
	var run_state: Node = root.get_node("RunState")
	var graybox_config: Script = load("res://scripts/graybox_config.gd") as Script
	var save_schema: Script = load("res://scripts/autoload/save_schema.gd") as Script
	var slot_count: int = int(save_schema.get_script_constant_map()["SLOT_COUNT"])

	var slot_id := clampi(int(args.get("slot", 1)), 1, slot_count)
	var display_name := str(args.get("name", "Playtest")).strip_edges()
	if display_name.is_empty():
		display_name = "Playtest"
	var do_wipe := bool(args.get("wipe", true))

	save_service.call("restore_default_paths")
	if do_wipe:
		var wiped: Dictionary = save_service.call("wipe_all_slots")
		if not bool(wiped.get("ok", false)):
			push_error(str(wiped.get("error", "wipe failed")))
			quit(1)
			return
	elif bool(save_service.call("has_save", slot_id)):
		var deleted: Dictionary = save_service.call("delete_slot", slot_id)
		if not bool(deleted.get("ok", false)):
			push_error(str(deleted.get("error", "could not clear target slot")))
			quit(1)
			return

	var preset: Dictionary = PRESETS[preset_id]
	var campaign_id := str(preset["campaign_id"])
	var initial_save: Dictionary = run_state.call("new_run_save", slot_id, display_name, campaign_id)
	var created: Dictionary = save_service.call("create_slot", slot_id, display_name, initial_save)
	if not bool(created.get("ok", false)):
		push_error(str(created.get("error", "create_slot failed")))
		quit(1)
		return

	run_state.call("reset_new_run", slot_id, display_name, campaign_id)
	var start_error := str(run_state.get("last_error"))
	if not start_error.is_empty():
		push_error(start_error)
		quit(1)
		return

	run_state.call("set_chapter", str(preset["chapter"]))
	run_state.call("set_site", str(preset["site"]))
	for flag in preset["flags"]:
		run_state.call("record_story_flag", str(flag), true)

	var scene_id := str(preset["scene_id"])
	var checkpoint_id := str(preset["checkpoint_id"])
	var spawn: Vector2
	if preset.has("spawn"):
		spawn = preset["spawn"] as Vector2
	else:
		var checkpoints: Dictionary = graybox_config.get_script_constant_map()["SAFE_CHECKPOINTS"]
		var spawns: Dictionary = graybox_config.get_script_constant_map()["SAFE_SPAWNS"]
		if checkpoints.has(checkpoint_id):
			spawn = checkpoints[checkpoint_id] as Vector2
		else:
			spawn = spawns[scene_id] as Vector2

	var candidate: Dictionary = run_state.call(
		"build_safe_boundary_candidate",
		scene_id,
		checkpoint_id,
		spawn,
		true,
	)
	var committed: Dictionary = save_service.call("commit_safe_boundary", candidate)
	if not bool(committed.get("ok", false)):
		push_error(str(committed.get("error", "commit_safe_boundary failed")))
		quit(1)
		return

	var inspected: Dictionary = save_service.call("inspect_slot", slot_id)
	print(
		"SEEDED preset=%s slot=%d name=%s scene=%s checkpoint=%s ok=%s"
		% [
			preset_id,
			slot_id,
			display_name,
			str(inspected.get("scene_id", "")),
			str((inspected.get("durable", {}) as Dictionary).get("checkpoint_id", "")),
			str(inspected.get("ok", false)),
		]
	)
	quit(0 if bool(inspected.get("ok", false)) else 1)


func _print_presets() -> void:
	print("Playtest seed presets:")
	var ids: Array = PRESETS.keys()
	ids.sort()
	for preset_id in ids:
		var preset: Dictionary = PRESETS[preset_id]
		print(
			"  %s  →  %s (%s / %s)"
			% [preset_id, str(preset["blurb"]), str(preset["scene_id"]), str(preset["checkpoint_id"])]
		)


func _parse_args(user_args: PackedStringArray) -> Dictionary:
	var out := {"wipe": true}
	var i := 0
	while i < user_args.size():
		var token := str(user_args[i])
		match token:
			"--list":
				out["list"] = true
			"--wipe":
				out["wipe"] = true
			"--no-wipe":
				out["wipe"] = false
			"--preset", "--slot", "--name":
				if i + 1 >= user_args.size():
					push_error("Missing value after %s" % token)
					break
				i += 1
				var key := token.trim_prefix("--")
				out[key] = str(user_args[i])
			_:
				if token.begins_with("--"):
					push_error("Unknown option %s" % token)
		i += 1
	return out
