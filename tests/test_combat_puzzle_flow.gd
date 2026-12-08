extends RefCounted

const PuzzleState = preload("res://scripts/challenges/puzzle_state.gd")
const RunStateLogic = preload("res://scripts/autoload/run_state_logic.gd")


func test_recovery_restores_checkpoint_local_snapshot_only() -> Dictionary:
	var checkpoint_puzzle := PuzzleState.new(3)
	checkpoint_puzzle.activate_switch(0)
	var checkpoint_transient := RunStateLogic.fresh_transient()
	checkpoint_transient["player_hp"] = 7
	checkpoint_transient["demon_hp"] = 1
	checkpoint_transient["puzzle"] = checkpoint_puzzle.to_dictionary()
	var durable := {
		"checkpoint_id": "arena-checkpoint",
		"checkpoint_scene": "arena",
		"checkpoint_position": [272.0, 288.0],
		"arena_arrived": true,
		"saved_reply": "durable",
	}
	var live := checkpoint_transient.duplicate(true)
	live["player_hp"] = 0
	live["demon_hp"] = 0
	live["puzzle"] = PuzzleState.new(3).to_dictionary()
	var recovered := RunStateLogic.recover(durable, checkpoint_transient, live)
	return _expect(
		recovered.transient == checkpoint_transient
		and recovered.durable == durable
		and recovered.transient.player_hp == 7
		and recovered.transient.demon_hp == 1
		and recovered.transient.puzzle.progress == [true, false, false],
		"failure recovery must overlay local checkpoint state without rewinding durable progress",
	)


func test_run_state_puzzle_reset_preserves_other_state() -> Dictionary:
	RunState.reset_new_run(1, "Reset Test")
	RunState.set_safe_boundary(
		"arena",
		"arena-checkpoint",
		GrayboxConfig.SAFE_CHECKPOINTS["arena-checkpoint"],
	)
	RunState.transient["player_hp"] = 6
	RunState.transient["demon_hp"] = 1
	var puzzle := PuzzleState.new(3)
	puzzle.activate_switch(0)
	RunState.transient["puzzle"] = puzzle.to_dictionary()
	var durable_before := RunState.durable.duplicate(true)
	var reset := RunState.reset_local_puzzle()
	return _expect(
		reset.progress == [false, false, false]
		and RunState.transient.player_hp == 6
		and RunState.transient.demon_hp == 1
		and RunState.durable == durable_before,
		"run-state reset must be local to the puzzle",
	)


func test_arena_exposes_puzzle_feedback_and_controls() -> Dictionary:
	var scene := load(GrayboxConfig.ARENA_SCENE) as PackedScene
	if scene == null:
		return {"ok": false, "message": "arena scene did not load"}
	var arena := scene.instantiate()
	var puzzle := arena.get_node_or_null("LocalPuzzle")
	var hud := arena.get_node_or_null("HUD")
	var hp := hud.get_node_or_null("Diagnostics") if hud != null else null
	var hint_button := hud.get_node_or_null("HintButton") if hud != null else null
	var reset_button := hud.get_node_or_null("ResetPuzzleButton") if hud != null else null
	arena.queue_free()
	return _expect(
		puzzle != null
		and hp != null
		and hint_button != null
		and reset_button != null
		and str(hint_button.text).to_upper().contains("H")
		and str(reset_button.text).to_upper().contains("R"),
		"arena must expose puzzle, HP/protection feedback, hint, and local reset controls",
	)


func test_scene_does_not_reconstruct_defeated_demon_as_active() -> Dictionary:
	RunState.reset_new_run(1, "Defeated Demon")
	RunState.transient["demon_hp"] = 0
	var scene := load("res://scenes/graybox/target_actor.tscn") as PackedScene
	var demon := scene.instantiate()
	demon.target_kind = "demon"
	Engine.get_main_loop().root.add_child(demon)
	await Engine.get_main_loop().process_frame
	var finalized: bool = demon.collision_layer == 0 and demon.collision_mask == 0
	demon.queue_free()
	await Engine.get_main_loop().process_frame
	return _expect(
		finalized,
		"zero-HP checkpoint state must reconstruct as safely defeated",
	)


func test_pause_blocks_direct_hint_and_reset_actions() -> Dictionary:
	var scene := load(GrayboxConfig.ARENA_SCENE) as PackedScene
	var arena := scene.instantiate()
	Engine.get_main_loop().root.add_child(arena)
	await Engine.get_main_loop().process_frame
	var puzzle: Node = arena.get_node("LocalPuzzle")
	var hud: Node = arena.get_node("HUD")
	var before: Dictionary = puzzle._state.to_dictionary()
	hud._set_pause(true)
	hud._request_hint()
	hud._reset_puzzle()
	await Engine.get_main_loop().process_frame
	var after: Dictionary = puzzle._state.to_dictionary()
	hud._set_pause(false)
	arena.queue_free()
	await Engine.get_main_loop().process_frame
	return _expect(
		before == after,
		"pause must block direct hint and reset handlers",
	)


func test_overlapping_relay_exit_preserves_remaining_target() -> Dictionary:
	var scene := load(GrayboxConfig.ARENA_SCENE) as PackedScene
	var arena := scene.instantiate()
	Engine.get_main_loop().root.add_child(arena)
	await Engine.get_main_loop().process_frame
	var puzzle: Node = arena.get_node("LocalPuzzle")
	var player: Node = arena.get_node("Player")
	puzzle._on_relay_body_entered(player, 1)
	puzzle._on_relay_body_entered(player, 2)
	puzzle._on_relay_body_exited(player, 2)
	var active: int = puzzle._nearby_relay
	arena.queue_free()
	await Engine.get_main_loop().process_frame
	return _expect(
		active == 1,
		"leaving one overlapping relay must retain the other active relay",
	)


func test_relay_activation_keeps_player_control_while_marking_transient_only() -> Dictionary:
	RunState.reset_new_run(1, "Relay Control")
	RunState.set_safe_boundary(
		"arena",
		"arena-arrival",
		GrayboxConfig.SAFE_SPAWNS["arena"],
	)
	var scene := load(GrayboxConfig.ARENA_SCENE) as PackedScene
	var arena := scene.instantiate()
	Engine.get_main_loop().root.add_child(arena)
	await Engine.get_main_loop().process_frame
	var puzzle: Node = arena.get_node("LocalPuzzle")
	var player: Node = arena.get_node("Player")
	puzzle._on_relay_body_entered(player, 0)
	puzzle._activate_relay(0)
	await Engine.get_main_loop().process_frame
	var keeps_control: bool = (
		RunState.has_unsafe_state()
		and RunState.unsafe_reason() == "transient-only"
		and not RunState.blocks_player_control()
		and bool(puzzle._state.progress[0])
	)
	RunState.enter_unsafe_state("menu")
	var menu_still_blocks: bool = RunState.blocks_player_control()
	RunState.leave_unsafe_state("menu")
	arena.queue_free()
	await Engine.get_main_loop().process_frame
	return _expect(
		keeps_control and menu_still_blocks,
		"relay progress must mark transient-only without freezing controls",
	)


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message if not condition else ""}
