extends Node

const SAVE_PATH := "user://ancient_village_save.json"

var pending_load_on_world_ready: bool = false


func has_save_file() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game(player_node: Node = null) -> bool:
	var pl := player_node
	if pl == null:
		var players := get_tree().get_nodes_in_group("player")
		if not players.is_empty():
			pl = players[0]

	var player_dict := {"mode": "3d", "x": 0.0, "y": 0.1, "z": 4.8, "facing_dir": "up"}
	if pl is Node3D:
		var p3 := pl as Node3D
		player_dict = {
			"mode": "3d",
			"x": p3.global_position.x,
			"y": p3.global_position.y,
			"z": p3.global_position.z,
			"facing_dir": str(p3.get("facing_dir")) if "facing_dir" in p3 else "down"
		}
	elif pl is Node2D:
		var p2 := pl as Node2D
		player_dict = {
			"mode": "2d",
			"x": p2.global_position.x,
			"y": p2.global_position.y,
			"facing_dir": str(p2.get("facing_dir")) if "facing_dir" in p2 else "down"
		}

	var payload := {
		"version": 2,
		"game": "MYSTIC ISLAND: The Forgotten World - Ancient Village (3D 64-bit)",
		"timestamp": Time.get_datetime_string_from_system(),
		"player": player_dict,
		"game_state": GameState.to_save_dict(),
		"inventory": InventoryManager.to_save_dict(),
		"quests": QuestManager.to_save_dict()
	}

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Failed to write save file: " + SAVE_PATH)
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	GameState.notify("Progress permainan 3D berhasil disimpan (JSON)!", Color(0.55, 0.95, 1.0))
	return true


func load_game(apply_to_active_world: bool = true) -> Dictionary:
	if not has_save_file():
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}

	InventoryManager.load_from_dict(parsed.get("inventory", {}))
	GameState.load_from_dict(parsed.get("game_state", {}))
	QuestManager.load_from_dict(parsed.get("quests", {}))

	if apply_to_active_world:
		var players := get_tree().get_nodes_in_group("player")
		var p_data: Dictionary = parsed.get("player", {})
		if not players.is_empty():
			var pl := players[0]
			if pl is Node3D and str(p_data.get("mode", "3d")) == "3d":
				(pl as Node3D).global_position = Vector3(
					float(p_data.get("x", 0.0)),
					float(p_data.get("y", 0.1)),
					float(p_data.get("z", 4.8))
				)
			elif pl is Node2D and str(p_data.get("mode", "")) == "2d":
				(pl as Node2D).global_position = Vector2(
					float(p_data.get("x", 576.0)),
					float(p_data.get("y", 452.0))
				)
			if "facing_dir" in pl:
				pl.set("facing_dir", str(p_data.get("facing_dir", "down")))
		var worlds := get_tree().get_nodes_in_group("world_controller")
		if not worlds.is_empty() and worlds[0].has_method("sync_after_load"):
			worlds[0].call("sync_after_load")
		GameState.notify("Data permainan berhasil dimuat!", Color(0.6, 1.0, 0.78))

	return parsed
