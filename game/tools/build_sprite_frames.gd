extends SceneTree

## Builds SpriteFrames for in-house single-row strips: hub props and Harbor Friend (story 4.4,
## tools/art/draw_hub_art.py) and the demon and innocent (story 4.5, tools/art/draw_combat_art.py).
## The player has its own multi-row builder (build_player_frames.gd). Rebuild after changing a
## sheet or the table:
##   uv run tools/art/draw_hub_art.py; uv run tools/art/draw_combat_art.py
##   Godot_console.exe --path game --headless --import
##   Godot_console.exe --path game --headless -s res://tools/build_sprite_frames.gd

## out: [sheet, frame size, {animation: [first frame, count, fps, loop]}]
const SETS := {
	"res://art/props/campfire.tres": [
		"res://art/props/campfire.png", Vector2i(16, 16),
		{"default": [0, 4, 8.0, true]},
	],
	"res://art/characters/npcs/harbor_friend.tres": [
		"res://art/characters/npcs/harbor_friend.png", Vector2i(16, 16),
		{"idle_down": [0, 2, 4.0, true], "react": [2, 2, 10.0, false]},
	],
	"res://art/characters/demons/imp.tres": [
		"res://art/characters/demons/imp.png", Vector2i(24, 32),
		{"idle": [0, 4, 6.0, true], "hit": [4, 2, 12.0, false], "defeat": [6, 4, 16.0, false]},
	],
	"res://art/characters/innocents/sheep.tres": [
		"res://art/characters/innocents/sheep.png", Vector2i(16, 16),
		{"idle": [0, 2, 4.0, true], "react": [2, 2, 10.0, false]},
	],
}


func _initialize() -> void:
	for out in SETS:
		var spec: Array = SETS[out]
		var tex := load(spec[0]) as Texture2D
		if tex == null:
			push_error("build_sprite_frames: cannot load %s (run --import first)" % spec[0])
			quit(1)
			return
		var size: Vector2i = spec[1]
		var frames := SpriteFrames.new()
		frames.remove_animation(&"default")
		var anims: Dictionary = spec[2]
		for anim_name in anims:
			var a: Array = anims[anim_name]
			frames.add_animation(anim_name)
			frames.set_animation_speed(anim_name, a[2])
			frames.set_animation_loop(anim_name, a[3])
			for i in int(a[1]):
				var atlas := AtlasTexture.new()
				atlas.atlas = tex
				atlas.region = Rect2((int(a[0]) + i) * size.x, 0, size.x, size.y)
				frames.add_frame(anim_name, atlas)
		var err := ResourceSaver.save(frames, out)
		if err != OK:
			push_error("build_sprite_frames: save %s failed (%s)" % [out, error_string(err)])
			quit(1)
			return
		print("build_sprite_frames: wrote %s (%d animations)" % [out, anims.size()])
	quit(0)
