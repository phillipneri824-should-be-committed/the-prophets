extends RefCounted

const END_ID := "__end__"


static func load_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("DialogueTreeLoader: cannot open %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("DialogueTreeLoader: invalid JSON at %s" % path)
		return {}
	return parsed


static func node_for(tree: Dictionary, node_id: String) -> Dictionary:
	var nodes: Variant = tree.get("nodes", {})
	if typeof(nodes) != TYPE_DICTIONARY:
		return {}
	var entry: Variant = nodes.get(node_id, null)
	if typeof(entry) != TYPE_DICTIONARY:
		return {}
	return entry


## The line a node says. A node may vary it by a remembered reply (story 6.2):
##   "text_by_reply": {"key": "call_reply", "lines": {"refuse": "You look cross…"}}
## picks the line stored for campaign reply `key`; `text` is the fallback.
static func text_for(node: Dictionary) -> String:
	var fallback := str(node.get("text", ""))
	var by_reply: Variant = node.get("text_by_reply", null)
	if typeof(by_reply) != TYPE_DICTIONARY:
		return fallback
	var key := str((by_reply as Dictionary).get("key", ""))
	var lines: Variant = (by_reply as Dictionary).get("lines", {})
	if key.is_empty() or typeof(lines) != TYPE_DICTIONARY:
		return fallback
	var reply := _campaign_reply(key)
	if reply.is_empty() or not (lines as Dictionary).has(reply):
		return fallback
	return str((lines as Dictionary)[reply])


static func _campaign_reply(key: String) -> String:
	var loop := Engine.get_main_loop() as SceneTree
	if loop == null:
		return ""
	var save := loop.root.get_node_or_null("SaveGame")
	if save == null or not save.has_method("campaign_reply"):
		return ""
	return str(save.call("campaign_reply", key))


static func resolve_next(tree: Dictionary, next_id: String) -> String:
	if next_id == END_ID:
		return END_ID
	if next_id.is_empty():
		return END_ID
	if not node_for(tree, next_id).is_empty():
		return next_id
	push_error("DialogueTreeLoader: missing node %s" % next_id)
	return END_ID