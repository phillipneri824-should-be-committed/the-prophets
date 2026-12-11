extends RefCounted

const DemonAttackStateScript = preload("res://scripts/actors/demon_attack_state.gd")
const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const EPS := 0.0001


func test_starts_idle_with_warning_and_hitbox_inactive() -> Dictionary:
	var state := DemonAttackStateScript.new()
	return _expect(
		state.phase == DemonAttackStateScript.Phase.IDLE
		and not state.is_warning()
		and is_equal_approx(state.warning_progress(), 0.0)
		and not state.hitbox_active(),
		"demon attack state must start in IDLE with warning and hitbox inactive",
	)


func test_phase_durations_and_warning_progress() -> Dictionary:
	var state := DemonAttackStateScript.new(0.70, 0.18, 0.80)
	var accepted := state.request_attack()
	var in_warning_start := state.is_warning() and not state.hitbox_active()
	var progress_start := state.warning_progress()

	state.advance(0.35)
	var progress_mid := state.warning_progress()
	var still_warning := state.is_warning() and not state.hitbox_active()

	state.advance(0.35 + EPS)
	var entered_active: bool = state.phase == DemonAttackStateScript.Phase.ACTIVE
	var hitbox_on := state.hitbox_active() and not state.is_warning()

	state.advance(0.18 - EPS * 2.0)
	var still_active: bool = state.phase == DemonAttackStateScript.Phase.ACTIVE and state.hitbox_active()

	state.advance(EPS * 2.0)
	var entered_cooldown: bool = state.phase == DemonAttackStateScript.Phase.COOLDOWN and not state.hitbox_active()

	state.advance(0.80 + EPS)
	var returned_idle: bool = state.phase == DemonAttackStateScript.Phase.IDLE and not state.hitbox_active()

	return _expect(
		accepted
		and in_warning_start
		and is_equal_approx(progress_start, 0.0)
		and absf(progress_mid - 0.5) < 0.01
		and still_warning
		and entered_active
		and hitbox_on
		and still_active
		and entered_cooldown
		and returned_idle,
		"demon cadence must follow WARNING (0.70s, smooth fill), ACTIVE (0.18s hitbox), COOLDOWN (0.80s), then IDLE",
	)


func test_warning_duration_clamps_to_06_08_band() -> Dictionary:
	var low := DemonAttackStateScript.new(0.20)
	var high := DemonAttackStateScript.new(1.50)
	return _expect(
		is_equal_approx(low.warning_duration, GrayboxConfig.DEMON_WARNING_MIN_SECONDS)
		and is_equal_approx(high.warning_duration, GrayboxConfig.DEMON_WARNING_MAX_SECONDS),
		"warning_duration must clamp to [0.60, 0.80] s",
	)


func test_request_ignored_outside_idle_and_cancel_resets() -> Dictionary:
	var state := DemonAttackStateScript.new()
	var first := state.request_attack()
	var in_warning := state.request_attack()
	state.advance(state.warning_duration + EPS)
	var in_active := state.request_attack()
	state.cancel()
	var after_cancel_idle: bool = state.phase == DemonAttackStateScript.Phase.IDLE and not state.hitbox_active()
	var restart := state.request_attack()
	return _expect(
		first and not in_warning and not in_active and after_cancel_idle and restart,
		"request_attack must be ignored outside IDLE and cancel() must return to IDLE",
	)


func test_demon_hp_pips_replace_label_and_reflect_damage() -> Dictionary:
	var prev_demon_hp: Variant = RunState.transient.get("demon_hp", null)
	RunState.transient["demon_hp"] = 2

	var packed := load("res://scenes/graybox/target_actor.tscn") as PackedScene
	var demon := packed.instantiate()
	demon.target_kind = "demon"
	demon.starting_hp = 2

	var root := (Engine.get_main_loop() as SceneTree).root
	root.add_child(demon)

	var status := demon.get_node("Status") as Label
	var pips_node := demon.get_node("HpPips") as Node2D
	var pip0 := pips_node.get_child(0) as ColorRect
	var pip1 := pips_node.get_child(1) as ColorRect

	var initial_ok := (
		not status.visible
		and status.text == ""
		and pips_node.visible
		and pips_node.get_child_count() == 2
		and pip0.size == Vector2(3.0, 3.0)
		and pip1.size == Vector2(3.0, 3.0)
		and pip0.color == UiTheme.GOLD_GLOW
		and pip1.color == UiTheme.GOLD_GLOW
	)

	demon.receive_attack(1)
	var after_one_hit_ok := (
		pips_node.visible
		and pip0.color == UiTheme.GOLD_GLOW
		and pip1.color == UiTheme.INK
	)

	demon._state._next_attack_ms = 0
	demon.receive_attack(1)
	var after_defeat_ok := not pips_node.visible

	demon.free()
	if prev_demon_hp == null:
		RunState.transient.erase("demon_hp")
	else:
		RunState.transient["demon_hp"] = prev_demon_hp

	return _expect(
		initial_ok and after_one_hit_ok and after_defeat_ok,
		"demon must show 3x3 GOLD_GLOW/INK pips instead of DEMON HP label and hide pips on defeat",
	)


func test_arena_demon_has_attacks_disabled_and_ring_under_visual() -> Dictionary:
	var arena_packed := load(GrayboxConfig.ARENA_SCENE) as PackedScene
	var arena := arena_packed.instantiate()
	var demon := arena.get_node("Demon")
	var ring := demon.get_node("WarningRing") as Node2D
	var visual := demon.get_node("Visual") as AnimatedSprite2D
	var ok: bool = (
		demon.attacks_enabled == false
		and ring.get_index() < visual.get_index()
		and ring.ring_color == UiTheme.GOLD_BORDER
	)
	arena.free()
	return _expect(
		ok,
		"Epic 1 arena Demon must keep attacks_enabled=false and WarningRing drawn under Visual in GOLD_BORDER",
	)


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message if not condition else ""}
