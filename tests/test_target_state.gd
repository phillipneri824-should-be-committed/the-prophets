extends RefCounted

const TargetState = preload("res://scripts/actors/target_state.gd")


func test_innocent_never_loses_hp() -> Dictionary:
	var target := TargetState.new(TargetState.Kind.INNOCENT, 3)
	var outcome := target.receive_attack(9)
	return _expect(target.hp == 3 and not target.is_defeated and outcome.reacted, "innocent must only react")


func test_demon_loses_hp_and_defeats() -> Dictionary:
	var target := TargetState.new(TargetState.Kind.DEMON, 2)
	var first := target.receive_attack(1, 1000)
	var second := target.receive_attack(1, 1200)
	return _expect(
		first.reacted and first.damaged and second.defeated and target.is_defeated,
		"demon must take damage and defeat at zero HP",
	)


func test_target_ignores_held_attack_cooldown() -> Dictionary:
	var target := TargetState.new(TargetState.Kind.DEMON, 3)
	var first := target.receive_attack(1)
	var repeat := target.receive_attack(1)
	return _expect(first.damaged and not repeat.damaged and target.hp == 2, "attack cooldown must block repeats")


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message}
