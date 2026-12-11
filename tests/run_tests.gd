extends SceneTree

const TEST_SCRIPTS := [
	"res://tests/test_save_schema.gd",
	"res://tests/test_target_state.gd",
	"res://tests/test_run_state.gd",
	"res://tests/test_scene_smoke.gd",
	"res://tests/test_transition_flow.gd",
	"res://tests/test_save_service.gd",
	"res://tests/test_save_slots.gd",
	"res://tests/test_title_slots.gd",
	"res://tests/test_project_contract.gd",
	"res://tests/test_player_combat_state.gd",
	"res://tests/test_puzzle_state.gd",
	"res://tests/test_combat_puzzle_flow.gd",
	"res://tests/test_campaign_registry.gd",
	"res://tests/test_campaign_flow.gd",
	"res://tests/test_map_safety.gd",
	"res://tests/test_save_migration_safety.gd",
	"res://tests/test_safe_action_flow.gd",
	"res://tests/test_durable_state.gd",
	"res://tests/test_visual_foundation.gd",
	"res://tests/test_gath_hepher_call.gd",
	"res://tests/test_departure_and_map.gd",
	"res://tests/test_gath_hepher_aid.gd",
	"res://tests/test_gath_hepher_village.gd",
	"res://tests/test_gath_hepher_routines.gd",
	"res://tests/test_gath_hepher_greetings.gd",
	"res://tests/test_near_east_map.gd",
	"res://tests/test_town_fallback_reward_boundary.gd",
	"res://tests/test_ui_theme.gd",
	"res://tests/test_story_presentation.gd",
	"res://tests/test_boarding_and_storm_staging.gd",
	"res://tests/test_player_attack_state.gd",
	"res://tests/test_demon_attack_state.gd",
	"res://tests/test_storm_encounter.gd",
	"res://tests/test_overboard_transition.gd",
	"res://tests/test_storm_deck_variation.gd",
	"res://tests/test_storm_ship_motion.gd",
]

var _failures: int = 0
var _tests_run: int = 0


func _initialize() -> void:
	for path in TEST_SCRIPTS:
		var script: Script = load(path)
		if script == null:
			_fail("load", "Could not load %s" % path)
			continue
		if not script.can_instantiate():
			_fail("compile", "Could not instantiate %s" % path)
			continue
		var suite = script.new()
		for method in suite.get_method_list():
			var name: StringName = method["name"]
			if str(name).begins_with("test_"):
				_tests_run += 1
				var result: Dictionary = await suite.call(name)
				if result.get("ok", false) == true:
					print("PASS  %s::%s" % [path, name])
				else:
					_fail("%s::%s" % [path, name], result.get("message", "failed"))
		suite = null

	print("RESULT: %d passed, %d failed" % [_tests_run - _failures, _failures])
	quit(1 if _failures else 0)


func _fail(label: String, message: String) -> void:
	_failures += 1
	push_error("FAIL  %s: %s" % [label, message])
