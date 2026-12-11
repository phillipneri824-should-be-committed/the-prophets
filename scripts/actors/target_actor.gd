extends CharacterBody2D

const FRIENDLY_FRAMES := preload("res://art/characters/innocents/sheep.tres")
const DEMON_FRAMES := preload("res://art/characters/demons/imp.tres")

signal reacted(is_innocent: bool)

@export_enum("innocent", "demon") var target_kind: String = "innocent"
@export var starting_hp: int = 2
@export var hit_inert: bool = false
@onready var visual: AnimatedSprite2D = $Visual
@onready var status_label: Label = $Status

var _state: TargetState
var _reaction_tween: Tween
var _defeat_started := false
var _owns_interaction_lock := false


func _ready() -> void:
	visual.sprite_frames = DEMON_FRAMES if target_kind == "demon" else FRIENDLY_FRAMES
	visual.offset = Vector2(0, -16) if target_kind == "demon" else Vector2(0, -8)
	if visual.sprite_frames.has_animation(&"idle"):
		visual.play(&"idle")
	var kind := TargetState.Kind.INNOCENT
	if target_kind == "demon":
		kind = TargetState.Kind.DEMON
	_state = TargetState.new(kind, starting_hp)
	_sync_from_run_state()
	RunState.state_changed.connect(_sync_from_run_state)
	_update_status()


func _exit_tree() -> void:
	_release_interaction_lock()
	if RunState.state_changed.is_connected(_sync_from_run_state):
		RunState.state_changed.disconnect(_sync_from_run_state)


func receive_attack(damage: int) -> Dictionary:
	if hit_inert:
		return {"damaged": false, "reacted": false, "defeated": false}
	var result := _state.receive_attack(damage)
	if not result.reacted:
		return result
	reacted.emit(target_kind == "innocent")
	_play_reaction()
	if target_kind == "demon":
		RunState.transient["demon_hp"] = _state.hp
		RunState.state_changed.emit()
	_update_status()
	if result.defeated:
		_run_defeat()
	return result


func interact() -> void:
	_play_reaction()
	status_label.text = "harmless neighbor" if target_kind == "innocent" else "supernatural demon"
	if not bool(RunState.transient.get("interaction_active", false)):
		RunState.transient["interaction_active"] = true
		_owns_interaction_lock = true
	if _reaction_tween != null:
		await _reaction_tween.finished
	_release_interaction_lock()


func _play_reaction() -> void:
	if _reaction_tween != null:
		_reaction_tween.kill()
	_reaction_tween = create_tween()
	_reaction_tween.tween_property(visual, "position:y", visual.position.y - 5.0, 0.06)
	_reaction_tween.tween_property(visual, "position:y", visual.position.y, 0.08)


func _release_interaction_lock() -> void:
	if not _owns_interaction_lock:
		return
	RunState.transient["interaction_active"] = false
	_owns_interaction_lock = false


func _run_defeat() -> void:
	if _defeat_started:
		return
	_defeat_started = true
	collision_layer = 0
	collision_mask = 0
	var tween := create_tween()
	tween.tween_property(visual, "scale", Vector2(0.2, 0.0), 0.18)
	tween.tween_callback(queue_free)


func _update_status() -> void:
	if target_kind == "innocent":
		status_label.text = "INNOCENT\n(no damage)"
	else:
		status_label.text = "DEMON HP %d" % _state.hp


func _sync_from_run_state() -> void:
	if target_kind != "demon" or _state == null:
		return
	_state.hp = maxi(0, int(RunState.transient.get("demon_hp", starting_hp)))
	_state.is_defeated = _state.hp == 0
	_update_status()
	if _state.is_defeated:
		_run_defeat()
