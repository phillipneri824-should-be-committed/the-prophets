class_name RunStateLogic
extends RefCounted

const ItemRegistry = preload("res://scripts/data/item_registry.gd")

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
	"storm": {
		"wave": 0,
		"demons": [],
		"rescued": false,
	},
	"restore_grace_remaining": 0.0,
}


static func fresh_transient() -> Dictionary:
	return FRESH_TRANSIENT.duplicate(true)


static func fresh_durable(existing: Dictionary = {}) -> Dictionary:
	var state := existing.duplicate(true)
	var inventory: Variant = state.get("inventory", {})
	if not inventory is Dictionary:
		inventory = {}
	var normalized_inventory: Dictionary = inventory
	var optional_items: Array = normalized_inventory.get("optional_items", [])
	var protected_items: Array = normalized_inventory.get("protected_key_items", [])
	normalized_inventory["optional_items"] = optional_items.duplicate()
	normalized_inventory["protected_key_items"] = protected_items.duplicate()
	state["inventory"] = normalized_inventory
	state["rewards"] = (state.get("rewards", []) as Array).duplicate()
	state["story_flags"] = (state.get("story_flags", {}) as Dictionary).duplicate(true)
	state["reply_memory"] = (state.get("reply_memory", {}) as Dictionary).duplicate(true)
	state["site"] = str(state.get("site", ""))
	state["narrative_charge"] = str(state.get("narrative_charge", ""))
	var visited: Variant = state.get("visited_sites", [])
	if not visited is Array:
		visited = []
	state["visited_sites"] = (visited as Array).duplicate()
	var active_gate: Variant = state.get("active_gate", {})
	if not active_gate is Dictionary:
		active_gate = {}
	state["active_gate"] = (active_gate as Dictionary).duplicate(true)
	return state


static func set_site(durable: Dictionary, site_id: String) -> Dictionary:
	if site_id.strip_edges().is_empty():
		return _failure(durable, "Site identity is empty.")
	var state := fresh_durable(durable)
	var changed := str(state.get("site", "")) != site_id
	state["site"] = site_id
	var visited: Array = state["visited_sites"]
	if not visited.has(site_id):
		visited.append(site_id)
		state["visited_sites"] = visited
		changed = true
	return _changed(state) if changed else _unchanged(state)


static func set_narrative_charge(durable: Dictionary, charge_id: String) -> Dictionary:
	var state := fresh_durable(durable)
	if str(state.get("narrative_charge", "")) == charge_id:
		return _unchanged(state)
	state["narrative_charge"] = charge_id
	return _changed(state)


static func set_chapter(durable: Dictionary, chapter_id: String) -> Dictionary:
	if chapter_id.strip_edges().is_empty():
		return _failure(durable, "Chapter identity is empty.")
	var state := fresh_durable(durable)
	if str(state.get("campaign_chapter", "")) == chapter_id:
		return _unchanged(state)
	state["campaign_chapter"] = chapter_id
	return _changed(state)


static func set_active_gate(durable: Dictionary, gate: Dictionary) -> Dictionary:
	var state := fresh_durable(durable)
	var next_gate := gate.duplicate(true)
	if state.get("active_gate", {}) == next_gate:
		return _unchanged(state)
	state["active_gate"] = next_gate
	return _changed(state)


static func acquire_item(durable: Dictionary, item_id: String) -> Dictionary:
	var state := fresh_durable(durable)
	var item := ItemRegistry.get_item(item_id)
	if item.is_empty():
		return _failure(durable, "Unknown durable item.")
	var inventory: Dictionary = state["inventory"]
	var target: Array = []
	var kind: String = str(item.kind)
	if kind == "optional_item":
		target = inventory.get("optional_items", [])
		if target.has(item_id):
			return _unchanged(state)
		if target.size() >= ItemRegistry.OPTIONAL_CAPACITY:
			return _failure(durable, "The optional bag is full; the required-key space is unaffected.")
	elif kind == "required_key":
		target = inventory.get("protected_key_items", [])
		if target.has(item_id):
			return _unchanged(state)
	else:
		return _failure(durable, "That durable reward is not an inventory item.")
	target.append(item_id)
	if kind == "optional_item":
		inventory["optional_items"] = target
	else:
		inventory["protected_key_items"] = target
	state["inventory"] = inventory
	return _changed(state)


static func grant_reward(durable: Dictionary, reward_id: String) -> Dictionary:
	var state := fresh_durable(durable)
	if not ItemRegistry.has_kind(reward_id, "trophy"):
		return _failure(durable, "Unknown durable reward.")
	var rewards: Array = state["rewards"]
	if rewards.has(reward_id):
		return _unchanged(state)
	rewards.append(reward_id)
	state["rewards"] = rewards
	return _changed(state)


static func record_flag(
	durable: Dictionary,
	flag_id: String,
	value: bool = true,
) -> Dictionary:
	if flag_id.strip_edges().is_empty():
		return _failure(durable, "Story flag identity is empty.")
	var state := fresh_durable(durable)
	var flags: Dictionary = state["story_flags"]
	if flags.has(flag_id) and bool(flags[flag_id]) == value:
		return _unchanged(state)
	flags[flag_id] = value
	state["story_flags"] = flags
	return _changed(state)


static func remember_reply(
	durable: Dictionary,
	reply_id: String,
	choice_id: String,
) -> Dictionary:
	if reply_id.strip_edges().is_empty() or choice_id.strip_edges().is_empty():
		return _failure(durable, "Reply Memory requires an identity and choice.")
	var state := fresh_durable(durable)
	var replies: Dictionary = state["reply_memory"]
	if replies.has(reply_id) and str(replies[reply_id]) == choice_id:
		return _unchanged(state)
	replies[reply_id] = choice_id
	state["reply_memory"] = replies
	return _changed(state)


static func has_item(durable: Dictionary, item_id: String, kind: String = "") -> bool:
	var state := fresh_durable(durable)
	var item := ItemRegistry.get_item(item_id)
	if item.is_empty():
		return false
	if not kind.is_empty() and str(item.kind) != kind:
		return false
	var inventory: Dictionary = state["inventory"]
	var field := (
		"protected_key_items"
		if str(item.kind) == "required_key"
		else "optional_items"
	)
	return (inventory.get(field, []) as Array).has(item_id)


## Storm waves cleared so far. The durable CP3 flag wins over local transient state, so a restore
## from disk at CP3 never replays waves 1-3.
static func storm_waves_completed(durable: Dictionary, transient: Dictionary) -> int:
	var flags: Dictionary = durable.get("story_flags", {})
	if bool(flags.get("ship.cp3_reached", false)):
		return GrayboxConfig.STORM_WAVES.size()
	var storm: Dictionary = transient.get("storm", {})
	return clampi(int(storm.get("wave", 0)), 0, GrayboxConfig.STORM_WAVES.size())


## Where and how a local (in-session) Checkpoint restores: full HP, no protection, and the storm
## restore grace on the deck.
static func local_recovery(local: Dictionary) -> Dictionary:
	var transient: Dictionary = (local.get("transient", {}) as Dictionary).duplicate(true)
	var scene_id := str(local.get("scene_id", ""))
	transient["protection_remaining"] = 0.0
	transient["restore_grace_remaining"] = restore_grace_for(scene_id)
	return {
		"scene_id": scene_id,
		"spawn": local.get("spawn", Vector2.ZERO),
		"transient": transient,
	}


static func restore_grace_for(scene_id: String) -> float:
	return GrayboxConfig.STORM_RESTORE_GRACE_SECONDS if scene_id == "ship_deck" else 0.0


static func recover(
	durable: Dictionary,
	checkpoint_transient: Dictionary,
	_live_transient: Dictionary = {},
) -> Dictionary:
	return {
		"durable": durable.duplicate(true),
		"transient": checkpoint_transient.duplicate(true),
	}


static func _changed(durable: Dictionary) -> Dictionary:
	return {"ok": true, "changed": true, "durable": durable, "error": ""}


static func _unchanged(durable: Dictionary) -> Dictionary:
	return {"ok": true, "changed": false, "durable": durable, "error": ""}


static func _failure(durable: Dictionary, message: String) -> Dictionary:
	return {
		"ok": false,
		"changed": false,
		"durable": durable.duplicate(true),
		"error": message,
	}
