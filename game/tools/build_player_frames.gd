extends SceneTree

## Builds res://art/characters/player/player.tres, the prophet's SpriteFrames (story 4.3), from
## player.png (drawn by tools/art/draw_player.py). Rebuild after changing the sheet or the table:
##   uv run tools/art/draw_player.py
##   Godot_console.exe --path game --headless --import
##   Godot_console.exe --path game --headless -s res://tools/build_player_frames.gd
##
## Names follow docs/art-standards.md §5. Side views face right; player.gd mirrors with flip_h.

const SHEET := "res://art/characters/player/player.png"
const OUT := "res://art/characters/player/player.tres"
const CELL := 16

## name: [sheet row, first column, frame count, fps, loop]
const ANIMS := {
	# Top-down plane (four facings; left = right mirrored).
	"idle_down": [0, 0, 2, 4.0, true],
	"walk_down": [0, 2, 4, 8.0, true],
	"idle_up": [1, 0, 2, 4.0, true],
	"walk_up": [1, 2, 4, 8.0, true],
	"idle_right": [2, 0, 2, 4.0, true],
	"walk_right": [2, 2, 4, 8.0, true],
	# Side-scroll adventures.
	"idle": [2, 0, 2, 4.0, true],
	"run": [2, 2, 4, 10.0, true],
	"jump": [3, 0, 1, 8.0, false],
	"fall": [3, 1, 1, 8.0, false],
	"attack": [3, 2, 3, 12.0, false],
}


func _initialize() -> void:
	var tex := load(SHEET) as Texture2D
	if tex == null:
		push_error("build_player_frames: cannot load %s (run --import first)" % SHEET)
		quit(1)
		return
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for anim_name in ANIMS:
		var spec: Array = ANIMS[anim_name]
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, spec[3])
		frames.set_animation_loop(anim_name, spec[4])
		for i in int(spec[2]):
			var atlas := AtlasTexture.new()
			atlas.atlas = tex
			atlas.region = Rect2((int(spec[1]) + i) * CELL, int(spec[0]) * CELL, CELL, CELL)
			frames.add_frame(anim_name, atlas)
	var err := ResourceSaver.save(frames, OUT)
	if err != OK:
		push_error("build_player_frames: save failed (%s)" % error_string(err))
		quit(1)
		return
	print("build_player_frames: wrote %s (%d animations)" % [OUT, ANIMS.size()])
	quit(0)
