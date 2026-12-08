extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var title := load("res://scenes/graybox/title.tscn") as PackedScene
	if title == null:
		quit(1)
		return
	var instance := title.instantiate()
	root.add_child(instance)
	await process_frame
	quit()
