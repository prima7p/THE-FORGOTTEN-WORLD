extends Node

signal quests_updated
signal quest_accepted(quest_id: String)
signal quest_completed(quest_id: String)

const QUESTS_DB_PATH := "res://data/quests/quests.json"

var quest_defs: Array[Dictionary] = []
var quest_by_id: Dictionary = {}
# Status values: "locked", "available", "active", "completed"
var quest_status: Dictionary = {}


func _ready() -> void:
	_load_quest_database()
	reset_for_new_game()


func _load_quest_database() -> void:
	quest_defs.clear()
	quest_by_id.clear()
	if not FileAccess.file_exists(QUESTS_DB_PATH):
		push_error("Missing quests database: " + QUESTS_DB_PATH)
		return
	var file := FileAccess.open(QUESTS_DB_PATH, FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY and parsed.has("quests"):
		for q in parsed["quests"]:
			if typeof(q) == TYPE_DICTIONARY:
				quest_defs.append(q)
				quest_by_id[str(q["id"])] = q


func reset_for_new_game() -> void:
	quest_status.clear()
	for q in quest_defs:
		var qid := str(q["id"])
		if qid == "quest_5_return_elder":
			quest_status[qid] = "locked"
		else:
			quest_status[qid] = "available"
	quests_updated.emit()


func get_quest(quest_id: String) -> Dictionary:
	return quest_by_id.get(quest_id, {})


func get_status(quest_id: String) -> String:
	return str(quest_status.get(quest_id, "locked"))


func accept_quest(quest_id: String) -> bool:
	if not quest_by_id.has(quest_id):
		return false
	var st := get_status(quest_id)
	if st != "available":
		return false
	quest_status[quest_id] = "active"
	AudioManager.play_sfx("quest_accept")
	var title := str(quest_by_id[quest_id].get("title", quest_id))
	GameState.notify("Misi Diterima: " + title, Color(0.98, 0.88, 0.45))
	quest_accepted.emit(quest_id)
	refresh_all_quests()
	return true


func get_progress(quest_id: String) -> Dictionary:
	var q := get_quest(quest_id)
	if q.is_empty():
		return {"current": 0, "required": 1, "ready_to_turn_in": false}
	var obj_type := str(q.get("objective_type", ""))
	var req := int(q.get("required_count", 1))
	var cur := 0

	match obj_type:
		"welcome_tour":
			cur = mini(req, GameState.get_welcome_contact_count())
		"collect_item":
			var item_id := str(q.get("target_id", ""))
			cur = mini(req, InventoryManager.get_item_count(item_id))
		"forest_expedition":
			var p := 0
			if GameState.inspected_monolith:
				p += 1
			if InventoryManager.has_item("mystic_herb", 1):
				p += 1
			cur = mini(req, p)
		"report_elder":
			cur = 1 if (GameState.inspected_monolith or get_status("quest_4_ancient_forest") == "completed") else 0
		_:
			cur = 0

	return {
		"current": cur,
		"required": req,
		"ready_to_turn_in": cur >= req
	}


func is_ready_to_complete(quest_id: String) -> bool:
	if get_status(quest_id) != "active":
		return false
	return bool(get_progress(quest_id).get("ready_to_turn_in", false))


func complete_quest(quest_id: String) -> bool:
	if not is_ready_to_complete(quest_id):
		return false
	var q := get_quest(quest_id)
	var obj_type := str(q.get("objective_type", ""))
	if obj_type == "collect_item":
		var target_item := str(q.get("target_id", ""))
		var req := int(q.get("required_count", 1))
		InventoryManager.remove_item(target_item, req)
	elif obj_type == "report_elder":
		if InventoryManager.has_item("mystic_herb", 1):
			InventoryManager.remove_item("mystic_herb", 1)

	quest_status[quest_id] = "completed"
	var reward_gold := int(q.get("reward_gold", 0))
	if reward_gold > 0:
		GameState.add_gold(reward_gold)
	var reward_items: Dictionary = q.get("reward_items", {})
	for item_id in reward_items.keys():
		InventoryManager.add_item(str(item_id), int(reward_items[item_id]), true)

	AudioManager.play_sfx("quest_complete")
	var title := str(q.get("title", quest_id))
	GameState.notify("Misi Selesai: %s (+%d Gold)" % [title, reward_gold], Color(0.45, 1.0, 0.62))

	if quest_id == "quest_4_ancient_forest":
		if get_status("quest_5_return_elder") in ["locked", "available"]:
			quest_status["quest_5_return_elder"] = "active"
			GameState.notify("Misi Baru Aktif: Return to the Village Elder", Color(0.98, 0.88, 0.48))

	quest_completed.emit(quest_id)
	quests_updated.emit()
	return true


func refresh_all_quests() -> void:
	# Auto-complete quest_4_ancient_forest when player completes forest exploration
	if get_status("quest_4_ancient_forest") == "active" and is_ready_to_complete("quest_4_ancient_forest"):
		complete_quest("quest_4_ancient_forest")
		return
	# Even if player explored forest while quest_4 was still 'available', unlock quest_5 seamlessly once quest_4 is accepted
	quests_updated.emit()


func get_quests_for_npc_offer(npc_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for q in quest_defs:
		var qid := str(q["id"])
		if str(q.get("giver_id", "")) == npc_id and get_status(qid) == "available":
			# For Elder, prioritize offering in order so dialogue feels natural, while Quest Board shows all
			out.append(q)
	return out


func get_quests_for_npc_turn_in(npc_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for q in quest_defs:
		var qid := str(q["id"])
		if str(q.get("turn_in_id", "")) == npc_id and is_ready_to_complete(qid):
			out.append(q)
	return out


func get_available_board_quests() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for q in quest_defs:
		var qid := str(q["id"])
		if get_status(qid) == "available":
			out.append(q)
	return out


func get_active_quests() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for q in quest_defs:
		if get_status(str(q["id"])) == "active":
			out.append(q)
	return out


func get_all_quests() -> Array[Dictionary]:
	return quest_defs


func get_npc_marker_state(npc_id: String) -> String:
	if not get_quests_for_npc_turn_in(npc_id).is_empty():
		return "turn_in"
	if not get_quests_for_npc_offer(npc_id).is_empty():
		return "offer"
	return ""


func to_save_dict() -> Dictionary:
	return {
		"quest_status": quest_status.duplicate()
	}


func load_from_dict(data: Dictionary) -> void:
	reset_for_new_game()
	var saved_st: Dictionary = data.get("quest_status", {})
	for qid in saved_st.keys():
		if quest_by_id.has(str(qid)):
			quest_status[str(qid)] = str(saved_st[qid])
	quests_updated.emit()
