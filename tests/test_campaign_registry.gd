extends RefCounted


func test_registry_exposes_playable_campaigns_and_future_capacity() -> Dictionary:
	var registry_script := load("res://scripts/data/campaign_registry.gd")
	if registry_script == null:
		return {"ok": false, "message": "campaign registry is missing"}
	var campaigns: Array = registry_script.all_campaigns()
	var playable := campaigns.filter(func(entry): return bool(entry.available))
	var future := campaigns.filter(func(entry): return not bool(entry.available))
	var synthetic: Dictionary = registry_script.get_campaign(
		"graybox-synthetic"
	)
	var jonah: Dictionary = registry_script.get_campaign("jonah")
	return _expect(
		playable.size() >= 2
		and not future.is_empty()
		and synthetic.available
		and synthetic.start_scene == "town"
		and not str(synthetic.initial_chapter).is_empty()
		and not synthetic.initial_state.is_empty()
		and jonah.available
		and jonah.start_scene == "gath_hepher"
		and str(jonah.initial_chapter) == "the_call",
		"registry must define synthetic + Jonah playable campaigns and visible unavailable capacity",
	)


func test_schema_starts_and_validates_campaign_metadata() -> Dictionary:
	var registry_script := load("res://scripts/data/campaign_registry.gd")
	if registry_script == null:
		return {"ok": false, "message": "campaign registry is missing"}
	var save: Dictionary = RunState.new_run_save(
		1, "Synthetic Run", "graybox-synthetic"
	)
	var validated: Dictionary = SaveSchema.validate_save(save)
	return _expect(
		validated.ok
		and save.durable.campaign_chapter
			== registry_script.get_campaign("graybox-synthetic").initial_chapter
		and save.durable.campaign_state
			== registry_script.get_campaign("graybox-synthetic").initial_state.state,
		"new saves must derive chapter and initial state from the registry",
	)


func test_unknown_campaign_is_unavailable_and_preserved() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests(
		"campaign_unknown_test"
	)
	_remove_paths(paths)
	var created := SaveService.create_slot(
		1,
		"Known",
		RunState.new_run_save(1, "Known"),
	)
	var path: String = paths["1"]
	var parser := JSON.new()
	var parsed := parser.parse(FileAccess.get_file_as_string(path))
	if parsed != OK:
		_remove_paths(paths)
		SaveService.restore_default_paths()
		return {"ok": false, "message": "could not parse fixture"}
	var raw: Dictionary = parser.data.duplicate(true)
	raw["campaign_id"] = "unknown-future-campaign"
	var unknown_source := JSON.stringify(raw, "  ")
	FileAccess.open(path, FileAccess.WRITE).store_string(unknown_source)
	var before := FileAccess.get_file_as_string(path)
	var entry: Dictionary = SaveService.list_slots()[0]
	var continued := SaveService.continue_slot(1)
	var after := FileAccess.get_file_as_string(path)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		created.ok
		and entry.status == "unavailable"
		and entry.campaign_id == "unknown-future-campaign"
		and entry.display_name == "Known"
		and not continued.ok
		and before == after,
		"unknown campaign slots must remain listed, unavailable, and byte-preserved",
	)


func test_known_unavailable_campaign_is_preserved() -> Dictionary:
	var paths := SaveService.configure_slot_paths_for_tests(
		"campaign_unavailable_test"
	)
	_remove_paths(paths)
	SaveService.create_slot(
		1,
		"Future Slot",
		RunState.new_run_save(1, "Future Slot"),
	)
	var path: String = paths["1"]
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK:
		_remove_paths(paths)
		SaveService.restore_default_paths()
		return {"ok": false, "message": "could not parse fixture"}
	var raw: Dictionary = parser.data.duplicate(true)
	raw["campaign_id"] = "future-capacity-a"
	FileAccess.open(path, FileAccess.WRITE).store_string(JSON.stringify(raw, "  "))
	var before := FileAccess.get_file_as_string(path)
	var entry: Dictionary = SaveService.list_slots()[0]
	var continued := SaveService.continue_slot(1)
	var after := FileAccess.get_file_as_string(path)
	_remove_paths(paths)
	SaveService.restore_default_paths()
	return _expect(
		entry.status == "unavailable"
		and entry.campaign_id == "future-capacity-a"
		and entry.display_name == "Future Slot"
		and entry.campaign_display_name == "Future Campaign A"
		and not continued.ok
		and before == after,
		"registered but unavailable campaigns must remain non-interactive and preserved",
	)


func _expect(condition: bool, message: String) -> Dictionary:
	return {"ok": condition, "message": message if not condition else ""}


func _remove_paths(paths: Dictionary) -> void:
	var unique: Array[String] = []
	for key in paths:
		var path: String = str(paths[key])
		if unique.has(path):
			continue
		unique.append(path)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	if paths.has("directory"):
		DirAccess.remove_absolute(str(paths["directory"]))
