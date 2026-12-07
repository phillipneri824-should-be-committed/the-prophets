extends RefCounted

const PlayerCombatState = preload("res://scripts/actors/player_combat_state.gd")


func test_starts_with_centralized_eight_hp() -> Dictionary:
	var combat := PlayerCombatState.new()
	return _expect(
		GrayboxConfig.STARTING_HP == 8 and combat.hp == 8,
		"combat must start from the shared eight HP baseline",
	)


func test_exact_post_hit_protection_boundary() -> Dictionary:
	var combat := PlayerCombatState.new()
	var first := combat.receive_hit()
	combat.advance(GrayboxConfig.POST_HIT_PROTECTION_SECONDS - 0.001)
	var early := combat.receive_hit()
	var hp_after_early_hit := combat.hp
	combat.advance(0.001)
	var boundary := combat.receive_hit()
	return _expect(
		first.damaged
		and not early.damaged
		and hp_after_early_hit == 7
		and boundary.damaged
		and combat.hp == 6
		and is_equal_approx(
			combat.protection_remaining,
			GrayboxConfig.POST_HIT_PROTECTION_SECONDS,
		),
		"the hit at exactly 1.5 seconds must be accepted while earlier hits are blocked",
	)


func test_protected_hit_changes_no_hp_or_protection_state() -> Dictionary:
	var combat := PlayerCombatState.new()
	combat.receive_hit()
	combat.advance(0.25)
	var hp_before := combat.hp
	var protection_before := combat.protection_remaining
	var protected := combat.receive_hit(9)
	return _expect(
		not protected.damaged
		and combat.hp == hp_before
		and combat.protection_remaining == protection_before,
		"protected hits must not mutate combat recovery state",
	)


func test_damage_is_exactly_one_hp_and_clamps_at_zero() -> Dictionary:
	var combat := PlayerCombatState.new(1)
	var lethal := combat.receive_hit(99)
	combat.advance(GrayboxConfig.POST_HIT_PROTECTION_SECONDS)
	var after_death := combat.receive_hit()
	return _expect(
		lethal.damaged
		and lethal.defeated
		and combat.hp == 0
		and not after_death.damaged,
		"all standard harmful hits must remove one HP and stop at zero",
	)


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message if not condition else ""}
