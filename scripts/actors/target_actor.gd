extends CharacterBody2D

signal reacted(is_innocent: bool)

@export_enum("innocent", "demon") var target_kind: String = "innocent"
@export var starting_hp: int = 2
@onready var visual: ColorRect = $Visual
@onready var status_label: Label = $Status

var _state: TargetState
var _reaction_tween: Tween


func _ready() -> void:
	var kind := TargetState.Kind.INNOCENT
	if target_kind == "demon":
		kind = TargetState.Kind.DEMON
	_state = TargetState.new(kind, starting_hp)
	_update_status()


func receive_attack(damage: int) -> Dictionary:
	var result := _state.receive_attack(damage)
	if not result.reacted:
		return result
	reacted.emit(target_kind == "innocent")
	_play_reaction()
	_update_status()
	if result.defeated:
		_run_defeat()
	return result


func interact() -> void:
	_play_reaction()
	status_label.text = "harmless neighbor" if target_kind == "innocent" else "supernatural demon"


func _play_reaction() -> void:
	if _reaction_tween != null:
		_reaction_tween.kill()
	_reaction_tween = create_tween()
	_reaction_tween.tween_property(visual, "position:y", visual.position.y - 5.0, 0.06)
	_reaction_tween.tween_property(visual, "position:y", visual.position.y, 0.08)


func _run_defeat() -> void:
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
