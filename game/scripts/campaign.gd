class_name Campaign
extends RefCounted

## Campaign progress (story 6.1): which prophet's story is being played and how far it has got.
## One source for the prophet selection cards, the Continue and slot labels, and the saved shape.
##
## Saved by SaveGame under the key "campaign":
##   {"prophet": "jonah", "chapter": "the_call", "flags": {}, "replies": {}}
## A save without the key has no story started (empty dictionary here).

const JONAH := "jonah"

## Every prophet whose story is built, in card order. Nothing is ever locked (initiative C7).
## chapters: [id, display name] pairs, in story order. home_site: the registry site the new game
## opens in.
const PROPHETS := {
	JONAH: {
		"id": JONAH,
		"name": "Jonah",
		"sprite": "res://art/characters/player/player.tres",
		"home_site": "gath_hepher",
		"chapters": [
			["the_call", "The call"],
			["ship_and_storm", "Ship and storm"],
			["the_great_fish", "The great fish"],
			["road_to_nineveh", "Road to Nineveh"],
			["nineveh", "Nineveh"],
		],
	},
}


static func prophet_ids() -> Array:
	return PROPHETS.keys()


static func has_prophet(id: String) -> bool:
	return PROPHETS.has(id)


static func prophet(id: String) -> Dictionary:
	return PROPHETS.get(id, {})


static func prophet_name(id: String) -> String:
	return str(prophet(id).get("name", ""))


static func chapter_count(id: String) -> int:
	return (prophet(id).get("chapters", []) as Array).size()


static func first_chapter(id: String) -> String:
	var chapters := prophet(id).get("chapters", []) as Array
	return str(chapters[0][0]) if not chapters.is_empty() else ""


static func chapter_name(prophet_id: String, chapter_id: String) -> String:
	for pair in prophet(prophet_id).get("chapters", []):
		if str(pair[0]) == chapter_id:
			return str(pair[1])
	return ""


static func home_site(id: String) -> String:
	return str(prophet(id).get("home_site", ""))


## No story started: the shape old saves load into.
static func not_started() -> Dictionary:
	return {}


## A fresh campaign for the prophet: first chapter, no flags, no stored replies.
static func new_campaign(prophet_id: String) -> Dictionary:
	return {
		"prophet": prophet_id,
		"chapter": first_chapter(prophet_id),
		"flags": {},
		"replies": {},
	}


static func is_started(campaign: Dictionary) -> bool:
	return has_prophet(str(campaign.get("prophet", "")))


## Clean a loaded campaign: unknown prophet -> not started; missing parts -> defaults.
static func from_save(value: Variant) -> Dictionary:
	if not (value is Dictionary):
		return not_started()
	var d := value as Dictionary
	var prophet_id := str(d.get("prophet", ""))
	if not has_prophet(prophet_id):
		return not_started()
	var chapter := str(d.get("chapter", ""))
	if chapter_name(prophet_id, chapter).is_empty():
		chapter = first_chapter(prophet_id)
	var flags: Variant = d.get("flags", {})
	var replies: Variant = d.get("replies", {})
	return {
		"prophet": prophet_id,
		"chapter": chapter,
		"flags": (flags as Dictionary).duplicate(true) if flags is Dictionary else {},
		"replies": (replies as Dictionary).duplicate(true) if replies is Dictionary else {},
	}


## "Jonah · The call", or "" when no story is started.
static func label(campaign: Dictionary) -> String:
	if not is_started(campaign):
		return ""
	var prophet_id := str(campaign.get("prophet", ""))
	var chapter := chapter_name(prophet_id, str(campaign.get("chapter", "")))
	if chapter.is_empty():
		return prophet_name(prophet_id)
	return "%s · %s" % [prophet_name(prophet_id), chapter]
