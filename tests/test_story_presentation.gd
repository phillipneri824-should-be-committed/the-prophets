extends RefCounted

## The ported story presentation (UX spec section 3): the God's balloon's two-press pacing, the
## speaker bubble's reply cursor, and the NPC nameplate and "[E] Talk" prompt.

const NPC_SCENE := "res://scenes/campaigns/jonah/story_npc.tscn"


func test_gods_balloon_finishes_then_closes_on_two_presses() -> Dictionary:
	var heaven := HeavenBalloon.new()
	Engine.get_main_loop().root.add_child(heaven)
	var closed := [false]
	heaven.line_closed.connect(func() -> void: closed[0] = true)
	heaven.show_line("Jonah, son of Amittai.")
	var typing_before := heaven.is_typing()
	var first_press := heaven.advance()
	var done_after_first := heaven.is_line_done()
	var closed_after_first: bool = closed[0]
	var second_press := heaven.advance()
	var ok: bool = (
		typing_before
		and first_press
		and done_after_first
		and not closed_after_first
		and second_press
		and closed[0]
		and not heaven.is_line_done()
	)
	heaven.queue_free()
	return {
		"ok": ok,
		"message": "the first press must finish the type-out and the second must close the line",
	}


func test_speaker_bubble_reply_cursor_wraps_both_ways() -> Dictionary:
	var bubble := SpeakerBubble.new()
	bubble.show_replies(["Nineveh? But they're our enemies!", "…", "Shalom and farewell"])
	bubble.move_selection(-1)
	var wrapped_up := bubble.selected_reply()
	bubble.move_selection(1)
	var back_to_top := bubble.selected_reply()
	bubble.select_reply(1)
	var picked := bubble.selected_reply()
	bubble.free()
	return {
		"ok": wrapped_up == 2 and back_to_top == 0 and picked == 1,
		"message": "reply cursor must wrap at both ends and select by index",
	}


func test_speaker_bubble_typing_finishes_on_one_press() -> Dictionary:
	var bubble := SpeakerBubble.new()
	bubble.show_line("Morning, Jonah! Fine day in Gath-hepher.")
	var was_typing := bubble.is_typing()
	var finished := bubble.finish_if_typing()
	var nothing_left := not bubble.finish_if_typing()
	bubble.free()
	return {
		"ok": was_typing and finished and nothing_left,
		"message": "one press must show the whole line; the next press must report nothing to finish",
	}


func test_npc_prompt_and_nameplate_follow_the_call_and_chat_state() -> Dictionary:
	var previous_flags: Dictionary = RunState.durable.get("story_flags", {}).duplicate(true)
	var previous_dialogue: Variant = RunState.transient.get("dialogue_active", false)
	RunState.durable["story_flags"] = {}
	RunState.transient["dialogue_active"] = false
	var npc := (load(NPC_SCENE) as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(npc)
	await Engine.get_main_loop().process_frame
	var prompt_hidden_before_call := not (npc.get_node("Prompt") as Label).visible

	RunState.durable["story_flags"] = {"heard_call": true}
	RunState.transient["dialogue_active"] = true
	await Engine.get_main_loop().process_frame
	var nameplate_hidden_during_chat := not (npc.get_node("Status") as Label).visible
	var prompt_hidden_during_chat := not (npc.get_node("Prompt") as Label).visible

	RunState.transient["dialogue_active"] = false
	npc.queue_free()
	await Engine.get_main_loop().process_frame
	RunState.durable["story_flags"] = previous_flags
	RunState.transient["dialogue_active"] = previous_dialogue
	return {
		"ok": prompt_hidden_before_call and nameplate_hidden_during_chat and prompt_hidden_during_chat,
		"message": "prompt must stay hidden before the call; nameplate and prompt must hide during a chat",
	}
