class_name CampaignRegistry
extends RefCounted

const DEFAULT_CAMPAIGN_ID := "graybox-synthetic"

const CAMPAIGNS := [
	{
		"id": DEFAULT_CAMPAIGN_ID,
		"display_name": "Synthetic Shared-State Campaign",
		"available": true,
		"unavailable_reason": "",
		"start_scene": "town",
		"completion_scene": "complete",
		"initial_chapter": "shared-state-proof",
		"initial_state": {
			"state": "active",
			"checkpoint_id": "town-arrival",
			"checkpoint_scene": "town",
			"checkpoint_position": [96.0, 272.0],
			"arena_arrived": false,
		},
		"scenes": ["town", "arena", "complete"],
		"map_guidance": {
			"title": "SYNTHETIC CAMPAIGN WHOLE MAP",
			"safe_scene_ids": ["town"],
			"sites": [
				{
					"id": "town",
					"name": "TEST TOWN",
					"marker": "[S]",
					"description": "Safe top-down hub",
				},
				{
					"id": "arena",
					"name": "TEST ARENA",
					"marker": "[S]",
					"description": "Active adventure route",
				},
			],
			"active_gate": {
				"from_site": "town",
				"to_site": "arena",
				"label": "ACTIVE GATE • EAST TOWN EXIT → TEST ARENA",
			},
			"legend": (
				"[YOU] current location   [S] site marker   [GATE] Active Gate\n"
				+ "Bracket labels and words identify every symbol without color."
			),
		},
	},
	{
		"id": "jonah",
		"display_name": "Jonah Campaign",
		"available": true,
		"unavailable_reason": "",
		"start_scene": "gath_hepher",
		"completion_scene": "",
		"initial_chapter": "the_call",
		"initial_state": {
			"state": "active",
			"checkpoint_id": "gath_hepher-arrival",
			"checkpoint_scene": "gath_hepher",
			"checkpoint_position": [256.0, 272.0],
			"site": "gath_hepher",
			"narrative_charge": "",
			"visited_sites": ["gath_hepher"],
			"active_gate": {
				"from_site": "gath_hepher",
				"to_site": "call_place",
				"label": "ACTIVE GATE • STAY FOR THE CALL",
			},
		},
		"scenes": ["gath_hepher", "overworld", "blank_site", "joppa", "ship_deck", "great_fish"],
		"map_guidance": {
			"title": "JONAH CAMPAIGN WHOLE MAP",
			"safe_scene_ids": ["overworld"],
			"sites": [
				{
					"id": "gath_hepher",
					"name": "GATH-HEPHER",
					"marker": "[S]",
					"description": "Home town proving hub",
				},
				{
					"id": "call_place",
					"name": "CALL PLACE",
					"marker": "[S]",
					"description": "Skyward call gathering place",
				},
				{
					"id": "joppa",
					"name": "JOPPA",
					"marker": "[S]",
					"description": "Harbor departure gate",
				},
			],
			"active_gate": {
				"from_site": "gath_hepher",
				"to_site": "call_place",
				"label": "ACTIVE GATE • STAY FOR THE CALL",
			},
			"legend": (
				"[YOU] current location   [S] site marker   [GATE] Active Gate\n"
				+ "Bracket labels and words identify every symbol without color."
			),
		},
	},
	{
		"id": "future-capacity-a",
		"display_name": "Future Campaign A",
		"available": false,
		"unavailable_reason": "Planned campaign — not yet available.",
		"start_scene": "",
		"completion_scene": "",
		"initial_chapter": "",
		"initial_state": {},
		"scenes": [],
		"map_guidance": {},
	},
	{
		"id": "future-capacity-b",
		"display_name": "Future Campaign B",
		"available": false,
		"unavailable_reason": "Planned campaign — not yet available.",
		"start_scene": "",
		"completion_scene": "",
		"initial_chapter": "",
		"initial_state": {},
		"scenes": [],
		"map_guidance": {},
	},
]


static func all_campaigns() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for campaign in CAMPAIGNS:
		entries.append((campaign as Dictionary).duplicate(true))
	return entries


static func get_campaign(campaign_id: String) -> Dictionary:
	for campaign in CAMPAIGNS:
		if str(campaign.id) == campaign_id:
			return (campaign as Dictionary).duplicate(true)
	return {}


static func is_known(campaign_id: String) -> bool:
	return not get_campaign(campaign_id).is_empty()


static func is_available(campaign_id: String) -> bool:
	var campaign := get_campaign(campaign_id)
	return not campaign.is_empty() and bool(campaign.available)


static func is_campaign_scene(campaign_id: String, scene_id: String) -> bool:
	var campaign := get_campaign(campaign_id)
	return (
		not campaign.is_empty()
		and (campaign.scenes as Array).has(scene_id)
	)


static func display_name(campaign_id: String) -> String:
	var campaign := get_campaign(campaign_id)
	if campaign.is_empty():
		return "Unknown Campaign (%s)" % campaign_id
	return str(campaign.display_name)
