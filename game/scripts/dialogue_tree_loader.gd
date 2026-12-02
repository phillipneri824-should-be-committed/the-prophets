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


static func resolve_next(tree: Dictionary, next_id: String) -> String:
	if next_id == END_ID:
		return END_ID
	if next_id.is_empty():
		return END_ID
	if not node_for(tree, next_id).is_empty():
		return next_id
	push_error("DialogueTreeLoader: missing node %s" % next_id)
	return END_ID