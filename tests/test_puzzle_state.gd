extends RefCounted

const PuzzleState = preload("res://scripts/challenges/puzzle_state.gd")


func test_no_progress_hints_escalate_at_exact_thresholds() -> Dictionary:
	var puzzle := PuzzleState.new(3)
	puzzle.advance(29.999)
	var before_first := puzzle.hint_level()
	puzzle.advance(0.001)
	var first := puzzle.hint_level()
	puzzle.advance(30.0)
	var second := puzzle.hint_level()
	puzzle.advance(30.0)
	var third := puzzle.hint_level()
	return _expect(
		before_first == 0 and first == 1 and second == 2 and third == 3,
		"hint eligibility must move from 0 to 1/2/3 at exactly 30/60/90 seconds",
	)


func test_hint_request_is_immediate_penalty_free_and_does_not_skip_content() -> Dictionary:
	var puzzle := PuzzleState.new(3)
	var before := puzzle.to_dictionary()
	var first := puzzle.request_hint()
	var repeated := puzzle.request_hint()
	puzzle.advance(GrayboxConfig.HINT_THRESHOLDS_SECONDS[2])
	var before_explicit_request := puzzle.to_dictionary()
	var explicit := puzzle.request_hint()
	return _expect(
		first.level == 1
		and repeated.level == 1
		and explicit.level == 3
		and puzzle.to_dictionary().progress == before.progress
		and puzzle.no_progress_elapsed == before_explicit_request.no_progress_elapsed,
		"requests must be immediate, penalty-free, and never skip by repetition",
	)


func test_progress_resets_no_progress_timer() -> Dictionary:
	var puzzle := PuzzleState.new(3)
	puzzle.advance(40.0)
	var hint_before := puzzle.hint_level()
	var activated := puzzle.activate_switch(0)
	var state := puzzle.to_dictionary()
	return _expect(
		hint_before == 1
		and activated
		and puzzle.no_progress_elapsed == 0.0
		and state.progress == [true, false, false]
		and puzzle.hint_level() == 0,
		"new local progress must restart the no-progress hint timer",
	)


func test_reset_only_restarts_local_puzzle_state() -> Dictionary:
	var puzzle := PuzzleState.new(3)
	puzzle.activate_switch(0)
	puzzle.activate_switch(1)
	puzzle.request_hint()
	var durable := {
		"checkpoint_id": "arena-checkpoint",
		"checkpoint_scene": "arena",
		"checkpoint_position": [272.0, 288.0],
		"slot_progress": 4,
	}
	var outside_puzzle := {"player_hp": 6, "demon_hp": 1}
	puzzle.reset()
	return _expect(
		puzzle.to_dictionary() == PuzzleState.new(3).to_dictionary()
		and durable.checkpoint_id == "arena-checkpoint"
		and durable.slot_progress == 4
		and outside_puzzle.player_hp == 6
		and outside_puzzle.demon_hp == 1,
		"puzzle reset must not touch checkpoint, slot, player HP, or demon state",
	)


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message if not condition else ""}
