class_name RunStateLogic
extends RefCounted

const FRESH_TRANSIENT := {
	"player_hp": 8,
	"demon_hp": 2,
	"attack_on_cooldown": false,
	"protection_remaining": 0.0,
	"dialogue_active": false,
	"modal_active": false,
	"interaction_active": false,
	"puzzle": {
		"progress": [false, false, false],
		"no_progress_elapsed": 0.0,
		"completed": false,
	},
}


static func fresh_transient() -> Dictionary:
	return FRESH_TRANSIENT.duplicate(true)


static func recover(
	durable: Dictionary,
	checkpoint_transient: Dictionary,
	_live_transient: Dictionary = {},
) -> Dictionary:
	return {
		"durable": durable.duplicate(true),
		"transient": checkpoint_transient.duplicate(true),
	}
