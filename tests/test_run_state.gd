extends RefCounted

const RunStateLogic = preload("res://scripts/autoload/run_state_logic.gd")


func test_checkpoint_recovery_preserves_durable_state() -> Dictionary:
	var durable := {
		"checkpoint_id": "arena-arrival",
		"checkpoint_scene": "arena",
		"checkpoint_position": [96.0, 288.0],
		"arena_cleared": true,
	}
	var transient := {"player_hp": 0, "demon_hp": 1}
	var checkpoint_transient := RunStateLogic.fresh_transient()
	var recovered := RunStateLogic.recover(durable, checkpoint_transient, transient)
	return _expect(
		recovered.durable == durable
		and recovered.transient.player_hp == 8
		and recovered.transient.demon_hp == 2,
		"recovery must reset transient state only",
	)


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message}
