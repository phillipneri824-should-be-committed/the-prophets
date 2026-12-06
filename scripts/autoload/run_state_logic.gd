class_name RunStateLogic
extends RefCounted

const FRESH_TRANSIENT := {
	"player_hp": 3,
	"demon_hp": 2,
	"attack_on_cooldown": false,
}


static func recover(durable: Dictionary, _transient: Dictionary) -> Dictionary:
	return {
		"durable": durable.duplicate(true),
		"transient": FRESH_TRANSIENT.duplicate(true),
	}
