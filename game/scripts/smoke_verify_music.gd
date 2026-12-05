extends SceneTree

## Headless smoke: music. The overworld plays its looping theme and towns their looping town theme,
## both on the Music bus; walking between them crossfades (the old track stops, the new one is up
## to full volume), and coming back plays the first theme again.
## Run: Godot_console.exe --path game --headless -s res://scripts/smoke_verify_music.gd

const OVERWORLD := "res://scenes/overworld.tscn"
const TOWN := "res://scenes/town_joppa.tscn"
const OVERWORLD_THEME := "res://audio/music/the-prophets-overworld.ogg"
const TOWN_THEME := "res://audio/music/generic-town.ogg"
const SETTLE := 1.5

var _music: Node


func _initialize() -> void:
	call_deferred("_run")


func _run():
	await process_frame
	_music = get_root().get_node_or_null("Music")
	if _music == null:
		return _fail("Music autoload missing")
	for p in _music.get_children():
		if (p as AudioStreamPlayer).bus != &"Music":
			return _fail("music should play on the Music bus, got %s" % (p as AudioStreamPlayer).bus)
	var overworld_theme := load(OVERWORLD_THEME) as AudioStreamOggVorbis
	var town_theme := load(TOWN_THEME) as AudioStreamOggVorbis
	if overworld_theme == null or town_theme == null:
		return _fail("both themes should load as Ogg Vorbis streams")

	if not await _arrive(OVERWORLD, overworld_theme, "the overworld"):
		return
	if not await _arrive(TOWN, town_theme, "a town"):
		return
	if not await _arrive(OVERWORLD, overworld_theme, "the overworld again"):
		return

	print("smoke_verify_music: OK (Music bus, looping overworld and town themes, crossfade overworld → town → overworld)")
	quit(0)


## Open the scene, let the crossfade finish, and check only its theme plays, at full volume.
func _arrive(path: String, theme: AudioStream, where: String) -> bool:
	# Each arrival skips its entry autosave, so this never writes the player's save files.
	get_root().get_node("SaveGame").set("_suppress_entry_autosave", true)
	if change_scene_to_file(path) != OK:
		_fail("couldn't open %s" % path)
		return false
	await process_frame
	await process_frame
	if _music.call("current") != theme:
		_fail("%s should play its theme" % where)
		return false
	await create_timer(SETTLE).timeout
	var active := _music.call("active_player") as AudioStreamPlayer
	if not active.playing or active.stream != theme or active.volume_db < -1.0:
		_fail("%s's theme should be playing at full volume" % where)
		return false
	if not bool(active.stream.get("loop")):
		_fail("%s's theme should loop" % where)
		return false
	for p in _music.get_children():
		if p != active and (p as AudioStreamPlayer).playing:
			_fail("the previous theme should have faded out in %s" % where)
			return false
	return true


func _fail(message: String):
	push_error("smoke_verify_music: FAIL: " + message)
	quit(1)
