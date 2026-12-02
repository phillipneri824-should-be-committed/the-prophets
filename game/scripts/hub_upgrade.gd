extends Node

## Campfire Traveler's Blessing: take once for a durable move-speed bump.

signal panel_closed

const TOAST_DURATION_SEC := 3.5

var _open := false

@onready var _panel: Control = %UpgradePanel
@onready var _title: Label = %UpgradeTitle
@onready var _body: Label = %UpgradeBody
@onready var _accept_btn: Button = %UpgradeAcceptButton
@onready var _leave_btn: Button = %UpgradeLeaveButton
@onready var _toast: Label = %UpgradeToast
@onready var _dimmer: CanvasItem = %UpgradeDimmer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var hud := get_parent().get_node_or_null("UpgradeHud") as Node
	if hud != null:
		hud.process_mode = Node.PROCESS_MODE_ALWAYS
	if _accept_btn != null:
		_accept_btn.pressed.connect(_on_accept_pressed)
	if _leave_btn != null:
		_leave_btn.pressed.connect(close_panel)
	_hide_ui()


func is_open() -> bool:
	return _open


func is_taken() -> bool:
	if SaveGame.has_method("is_speed_blessing") and bool(SaveGame.call("is_speed_blessing")):
		return true
	var player := _find_player()
	if player != null and player.has_method("is_speed_blessed"):
		return bool(player.call("is_speed_blessed"))
	return false


func is_odd_job_completed() -> bool:
	var odd_job := _find_odd_job()
	if odd_job == null:
		return false
	if odd_job.has_method("is_completed"):
		return bool(odd_job.call("is_completed"))
	return false


## Offer is unlocked only after this visit's odd-job is done (maxed view still opens anytime).
func is_available() -> bool:
	return not is_taken() and is_odd_job_completed()


func can_open_panel() -> bool:
	return is_taken() or is_available()


func open_panel() -> void:
	if _open:
		return
	if not can_open_panel():
		return
	_open = true
	_show_content()
	if _dimmer != null:
		_dimmer.visible = true
	if _panel != null:
		_panel.visible = true
	get_tree().paused = true


func close_panel() -> void:
	if not _open:
		return
	_open = false
	_hide_ui()
	get_tree().paused = false
	panel_closed.emit()


func accept_blessing() -> void:
	if not is_available():
		return
	var player := _find_player()
	if SaveGame.has_method("grant_speed_blessing"):
		SaveGame.call("grant_speed_blessing")
	if player != null and player.has_method("apply_speed_blessing"):
		player.call("apply_speed_blessing")
	close_panel()
	_show_taken_toast()


func _find_odd_job() -> Node:
	var parent := get_parent()
	if parent != null:
		var sibling := parent.get_node_or_null("HubOddJob")
		if sibling != null:
			return sibling
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	var scene := tree.current_scene
	if scene != null:
		return scene.get_node_or_null("HubOddJob")
	return null


func _show_content() -> void:
	if is_taken():
		if _title != null:
			_title.text = "Traveler's Blessing"
		if _body != null:
			_body.text = "Already blessed. The campfire's warmth still walks with you."
		if _accept_btn != null:
			_accept_btn.visible = false
		if _leave_btn != null:
			_leave_btn.text = "Leave (Esc)"
	else:
		if _title != null:
			_title.text = "Traveler's Blessing"
		if _body != null:
			_body.text = "Accept a light blessing for the road — a lasting spring in your step."
		if _accept_btn != null:
			_accept_btn.visible = true
			_accept_btn.text = "Accept blessing"
		if _leave_btn != null:
			_leave_btn.text = "Leave (Esc)"


func _on_accept_pressed() -> void:
	accept_blessing()


func _hide_ui() -> void:
	if _dimmer != null:
		_dimmer.visible = false
	if _panel != null:
		_panel.visible = false


func _show_taken_toast() -> void:
	if _toast == null:
		return
	_toast.text = "Blessing taken!"
	_toast.visible = true
	var timer := get_tree().create_timer(TOAST_DURATION_SEC)
	timer.timeout.connect(_hide_toast)


func _hide_toast() -> void:
	if _toast != null:
		_toast.visible = false


func _find_player() -> CharacterBody2D:
	var parent := get_parent()
	if parent != null:
		var on_parent := parent.get_node_or_null("Player") as CharacterBody2D
		if on_parent != null:
			return on_parent
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	var scene := tree.current_scene
	if scene != null:
		return scene.get_node_or_null("Player") as CharacterBody2D
	return null
