class_name ItemRegistry
extends RefCounted

const OPTIONAL_CAPACITY := 2
const MAX_CHAPTER_REWARDS := 2
const REQUIRED_COMPLETION_KEY := "synthetic-gate-key"

const ITEMS := [
	{
		"id": "synthetic-town-token",
		"display_name": "Synthetic Town Token",
		"kind": "optional_item",
	},
	{
		"id": "synthetic-arena-token",
		"display_name": "Synthetic Arena Token",
		"kind": "optional_item",
	},
	{
		"id": "synthetic-spare-token",
		"display_name": "Synthetic Spare Token",
		"kind": "optional_item",
	},
	{
		"id": REQUIRED_COMPLETION_KEY,
		"display_name": "Synthetic Gate Key",
		"kind": "required_key",
	},
	{
		"id": "synthetic-keepsake-trophy",
		"display_name": "Synthetic Keepsake Trophy",
		"kind": "trophy",
	},
	{
		"id": "jonah-sheep-aid-trophy",
		"display_name": "Wool Tuft Keepsake",
		"kind": "trophy",
	},
]


static func get_item(item_id: String) -> Dictionary:
	for item in ITEMS:
		if str(item.id) == item_id:
			return (item as Dictionary).duplicate(true)
	return {}


static func has_kind(item_id: String, kind: String) -> bool:
	var item := get_item(item_id)
	return not item.is_empty() and str(item.kind) == kind


static func rewards_for_campaign(campaign_id: String) -> Array[Dictionary]:
	var prefix := "%s-" % campaign_id
	var results: Array[Dictionary] = []
	for item in ITEMS:
		var kind := str(item.get("kind", ""))
		if (kind == "trophy" or kind == "cosmetic") and str(item.get("id", "")).begins_with(prefix):
			results.append((item as Dictionary).duplicate(true))
	return results
