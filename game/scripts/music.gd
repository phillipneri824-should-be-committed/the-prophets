extends Node

## Background music (autoload "Music"). Two players on the Music bus that outlive scene changes, so
## a track keeps playing when a scene reloads itself and one track crossfades into the next.
## A scene that wants music calls Music.play(stream) on _ready and Music.stop() on _exit_tree;
## play() with the track already playing (or fading out) just brings it back up, no restart.
## Keeps playing while the tree is paused (pause menu).

const BUS := &"Music"
const FADE_IN := 1.0
const FADE_OUT := 0.8
const SILENT_DB := -60.0

var _players: Array[AudioStreamPlayer] = []
var _tweens: Array = [null, null]
var _active := 0
var _volume_db: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bus := BUS if AudioServer.get_bus_index(BUS) != -1 else &"Master"
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.name = "Player%d" % i
		p.bus = bus
		add_child(p)
		_players.append(p)


## The stream that is playing or fading in (null while silent or fading out).
func current() -> AudioStream:
	var p := _players[_active]
	if p.playing and not _fading_out(_active):
		return p.stream
	return null


## The player for the current track (for tests).
func active_player() -> AudioStreamPlayer:
	return _players[_active]


func play(stream: AudioStream, fade_in: float = FADE_IN) -> void:
	if stream == null:
		stop()
		return
	# Music always loops. Set here, not in the .import file: *.import is gitignored in this repo,
	# so an import-dock Loop setting would not reach a fresh clone.
	if "loop" in stream:
		stream.set("loop", true)
	var p := _players[_active]
	if p.playing and p.stream == stream:
		_fade(_active, _volume_db, fade_in, false)
		return
	# Fade the old track out on its player while the new one fades in on the other.
	if p.playing:
		_fade(_active, SILENT_DB, FADE_OUT, true)
	_active = 1 - _active
	p = _players[_active]
	_kill_tween(_active)
	p.stream = stream
	p.volume_db = SILENT_DB if fade_in > 0.0 else _volume_db
	p.play()
	_fade(_active, _volume_db, fade_in, false)


func stop(fade_out: float = FADE_OUT) -> void:
	for i in 2:
		if not _players[i].playing:
			continue
		if fade_out <= 0.0:
			_kill_tween(i)
			_players[i].stop()
		else:
			_fade(i, SILENT_DB, fade_out, true)


func _fade(i: int, target_db: float, seconds: float, stop_after: bool) -> void:
	_kill_tween(i)
	var p := _players[i]
	if seconds <= 0.0:
		p.volume_db = target_db
		if stop_after:
			p.stop()
		return
	var t := create_tween()
	t.tween_property(p, "volume_db", target_db, seconds)
	if stop_after:
		t.tween_callback(p.stop)
	t.set_meta("stop_after", stop_after)
	_tweens[i] = t


func _fading_out(i: int) -> bool:
	var t: Tween = _tweens[i]
	return t != null and t.is_running() and bool(t.get_meta("stop_after", false))


func _kill_tween(i: int) -> void:
	var t: Tween = _tweens[i]
	if t != null and t.is_valid():
		t.kill()
	_tweens[i] = null
