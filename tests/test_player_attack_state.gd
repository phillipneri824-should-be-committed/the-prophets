extends RefCounted

const PlayerAttackStateScript = preload("res://scripts/actors/player_attack_state.gd")
const EPS := 0.0001


func test_starts_idle_with_hitbox_inactive() -> Dictionary:
	var state := PlayerAttackStateScript.new()
	return _expect(
		state.phase == PlayerAttackStateScript.Phase.IDLE and not state.hitbox_active(),
		"attack state must start in IDLE with hitbox inactive",
	)


func test_phase_durations_and_hitbox_active_only_in_active() -> Dictionary:
	var state := PlayerAttackStateScript.new()
	var accepted := state.request_attack()
	var startup_at_start: bool = state.phase == PlayerAttackStateScript.Phase.STARTUP
	var hitbox_in_startup_start := state.hitbox_active()

	state.advance(GrayboxConfig.ATTACK_STARTUP_SECONDS - EPS)
	var still_startup: bool = state.phase == PlayerAttackStateScript.Phase.STARTUP
	var hitbox_in_startup_end := state.hitbox_active()

	state.advance(EPS * 2.0)
	var entered_active: bool = state.phase == PlayerAttackStateScript.Phase.ACTIVE
	var hitbox_in_active_start := state.hitbox_active()

	state.advance(GrayboxConfig.ATTACK_ACTIVE_SECONDS - EPS * 2.0)
	var still_active: bool = state.phase == PlayerAttackStateScript.Phase.ACTIVE
	var hitbox_in_active_end := state.hitbox_active()

	state.advance(EPS * 2.0)
	var entered_recovery: bool = state.phase == PlayerAttackStateScript.Phase.RECOVERY
	var hitbox_in_recovery_start := state.hitbox_active()

	state.advance(GrayboxConfig.ATTACK_RECOVERY_SECONDS - EPS * 2.0)
	var still_recovery: bool = state.phase == PlayerAttackStateScript.Phase.RECOVERY
	var hitbox_in_recovery_end := state.hitbox_active()

	state.advance(EPS * 2.0)
	var returned_idle: bool = state.phase == PlayerAttackStateScript.Phase.IDLE
	var hitbox_in_idle := state.hitbox_active()

	return _expect(
		accepted
		and startup_at_start
		and not hitbox_in_startup_start
		and still_startup
		and not hitbox_in_startup_end
		and entered_active
		and hitbox_in_active_start
		and still_active
		and hitbox_in_active_end
		and entered_recovery
		and not hitbox_in_recovery_start
		and still_recovery
		and not hitbox_in_recovery_end
		and returned_idle
		and not hitbox_in_idle,
		"attack cadence must follow 0.20s STARTUP, 0.18s ACTIVE (hitbox live), 0.22s RECOVERY, then IDLE",
	)


func test_request_ignored_outside_idle() -> Dictionary:
	var state := PlayerAttackStateScript.new()
	var first := state.request_attack()
	var in_startup := state.request_attack()
	state.advance(GrayboxConfig.ATTACK_STARTUP_SECONDS + EPS)
	var in_active := state.request_attack()
	state.advance(GrayboxConfig.ATTACK_ACTIVE_SECONDS)
	var in_recovery := state.request_attack()
	return _expect(
		first and not in_startup and not in_active and not in_recovery,
		"attack requests must be ignored during STARTUP, ACTIVE, and RECOVERY",
	)


func test_full_cycle_returns_to_idle_at_060_and_accepts_new_attack() -> Dictionary:
	var state := PlayerAttackStateScript.new()
	state.request_attack()
	state.advance(0.60)
	var is_idle_at_060: bool = state.phase == PlayerAttackStateScript.Phase.IDLE
	var second_accepted := state.request_attack()
	var in_startup_again: bool = state.phase == PlayerAttackStateScript.Phase.STARTUP
	return _expect(
		is_idle_at_060 and second_accepted and in_startup_again,
		"full cycle must return to IDLE at 0.60 s and accept a new attack",
	)


func test_can_move_true_in_all_phases() -> Dictionary:
	var state := PlayerAttackStateScript.new()
	var idle_move := state.can_move()
	state.request_attack()
	var startup_move := state.can_move()
	state.advance(GrayboxConfig.ATTACK_STARTUP_SECONDS + EPS)
	var active_move := state.can_move()
	state.advance(GrayboxConfig.ATTACK_ACTIVE_SECONDS)
	var recovery_move := state.can_move()
	return _expect(
		idle_move and startup_move and active_move and recovery_move,
		"can_move() must return true in IDLE, STARTUP, ACTIVE, and RECOVERY",
	)


func test_attack_reach_is_24_px_forward() -> Dictionary:
	var reach := GrayboxConfig.ATTACK_REACH_PX
	var center_offset := reach * 0.5
	var half_width := reach * 0.5
	var forward_edge := center_offset + half_width
	return _expect(
		is_equal_approx(reach, 24.0) and is_equal_approx(forward_edge, 24.0),
		"ATTACK_REACH_PX must be 24.0 with forward edge (center 12 + half-width 12) == 24.0",
	)


func test_scene_attack_area_matches_reach() -> Dictionary:
	var packed := load("res://scenes/graybox/side_scroll_player.tscn") as PackedScene
	var player := packed.instantiate()
	var area := player.get_node("AttackArea") as Area2D
	var shape := area.get_node("AttackShape") as CollisionShape2D
	var rect := shape.shape as RectangleShape2D
	var ok := (
		is_equal_approx(area.position.x, GrayboxConfig.ATTACK_REACH_PX * 0.5)
		and is_equal_approx(rect.size.x, GrayboxConfig.ATTACK_REACH_PX)
	)
	player.free()
	return _expect(
		ok,
		"side_scroll_player.tscn AttackArea must sit at x=12 with a 24 px wide AttackShape",
	)


func test_cancel_drops_swing_to_idle() -> Dictionary:
	var state := PlayerAttackStateScript.new()
	state.request_attack()
	state.advance(GrayboxConfig.ATTACK_STARTUP_SECONDS + EPS)
	state.cancel()
	return _expect(
		state.phase == PlayerAttackStateScript.Phase.IDLE and not state.hitbox_active(),
		"cancel() must return to IDLE and clear the hit area",
	)


func test_can_turn_only_when_idle() -> Dictionary:
	var state := PlayerAttackStateScript.new()
	var idle_turn := state.can_turn()
	state.request_attack()
	var startup_turn := state.can_turn()
	state.advance(GrayboxConfig.ATTACK_STARTUP_SECONDS + EPS)
	var active_turn := state.can_turn()
	state.advance(GrayboxConfig.ATTACK_ACTIVE_SECONDS + GrayboxConfig.ATTACK_RECOVERY_SECONDS + EPS)
	var after_turn := state.can_turn()
	return _expect(
		idle_turn and after_turn and not startup_turn and not active_turn,
		"can_turn() must be true only in IDLE so facing cannot flip mid-swing",
	)


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message if not condition else ""}
