extends CanvasLayer

## Autosave note (story 6.1, DESIGN.md "Saved note"): a small chip at the bottom right that shows
## "Saved" for about a second when SaveGame.save_noted fires, or "Couldn't save" in the same place
## when the write failed. Play goes on either way. Runs while paused so it never sticks on screen.

const SAVED := "Saved"
const NOT_SAVED := "Couldn't save"
const SHOW_SEC := 1.1

@onready var _chip: PanelContainer = $Chip
@onready var _label: Label = $Chip/Text

var _timer: SceneTreeTimer = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_chip.visible = false
	SaveGame.save_noted.connect(show_note)


## Show the chip: "Saved" when ok, else "Couldn't save".
func show_note(ok: bool) -> void:
	_label.text = SAVED if ok else NOT_SAVED
	_chip.visible = true
	_timer = get_tree().create_timer(SHOW_SEC, true)
	_timer.timeout.connect(_hide.bind(_timer))


func is_showing() -> bool:
	return _chip.visible


func text() -> String:
	return _label.text


func _hide(timer: SceneTreeTimer) -> void:
	# A newer note restarts the clock; only its own timer hides it.
	if timer == _timer:
		_chip.visible = false
