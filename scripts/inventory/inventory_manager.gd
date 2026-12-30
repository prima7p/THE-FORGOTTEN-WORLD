extends Node

signal inventory_changed
signal equipment_changed

const ITEMS_DB_PATH := "res://data/items/items.json"

var item_db: Dictionary = {}
var items: Dictionary = {}
var equipped: Dictionary = {
	"weapon": "",
	"armor": "",
	"boots": "",
	"charm": ""
}


func _ready() -> void:
	_load_item_database()
	reset_for_new_game()


func _load_item_database() -> void:
	if not FileAccess.file_exists(ITEMS_DB_PATH):
		push_error("Missing items database: " + ITEMS_DB_PATH)
		return
	var file := FileAccess.open(ITEMS_DB_PATH, FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY and parsed.has("items"):
		item_db = parsed["items"]


func reset_for_new_game() -> void:
	items.clear()
	equipped = {
		"weapon": "",
		"armor": "",
		"boots": "",
		"charm": ""
	}
	items["village_bread"] = 2
	items["health_potion"] = 1
	inventory_changed.emit()
	equipment_changed.emit()


func get_item_def(item_id: String) -> Dictionary:
	return item_db.get(item_id, {})


func get_item_name(item_id: String) -> String:
	var def := get_item_def(item_id)
	return str(def.get("name", item_id))


func get_item_count(item_id: String) -> int:
	return int(items.get(item_id, 0))


func has_item(item_id: String, min_count: int = 1) -> bool:
	return get_item_count(item_id) >= min_count


func add_item(item_id: String, amount: int = 1, silent: bool = false) -> void:
	if amount <= 0 or not item_db.has(item_id):
		return
	items[item_id] = get_item_count(item_id) + amount
	inventory_changed.emit()
	if not silent and GameState:
		GameState.notify("Memperoleh %dx %s" % [amount, get_item_name(item_id)], Color(0.6, 0.95, 0.72))
	if QuestManager:
		QuestManager.refresh_all_quests()


func remove_item(item_id: String, amount: int = 1) -> bool:
	var current := get_item_count(item_id)
	if current < amount:
		return false
	var remaining := current - amount
	if remaining <= 0:
		items.erase(item_id)
		for slot in equipped.keys():
			if equipped[slot] == item_id:
				equipped[slot] = ""
				equipment_changed.emit()
	else:
		items[item_id] = remaining
	inventory_changed.emit()
	if GameState:
		GameState.clamp_hp_to_max()
	if QuestManager:
		QuestManager.refresh_all_quests()
	return true


func use_or_equip_item(item_id: String) -> String:
	if not has_item(item_id):
		return "Item tidak ditemukan."
	var def := get_item_def(item_id)
	var item_type := str(def.get("type", ""))
	if item_type == "consumable":
		var heal_val := int(def.get("heal", 20))
		if GameState.hp >= GameState.get_max_hp():
			return "HP sudah penuh!"
		remove_item(item_id, 1)
		var healed := GameState.heal(heal_val)
		AudioManager.play_sfx("heal")
		var msg := "Menggunakan %s (+%d HP)" % [get_item_name(item_id), healed]
		GameState.notify(msg, Color(0.55, 1.0, 0.65))
		return msg
	elif item_type == "equipment":
		var slot := str(def.get("slot", "weapon"))
		if equipped.get(slot, "") == item_id:
			equipped[slot] = ""
			equipment_changed.emit()
			GameState.clamp_hp_to_max()
			AudioManager.play_sfx("interact")
			return "%s dilepas." % get_item_name(item_id)
		else:
			equipped[slot] = item_id
			equipment_changed.emit()
			GameState.stats_changed.emit()
			AudioManager.play_sfx("equip" if AudioManager.sfx_cache.has("equip") else "interact")
			var msg := "%s dipasang!" % get_item_name(item_id)
			GameState.notify(msg, Color(0.65, 0.88, 1.0))
			return msg
	return "Item quest ini dibutuhkan untuk menyelesaikan misi."


func is_equipped(item_id: String) -> bool:
	for slot in equipped.keys():
		if equipped[slot] == item_id:
			return true
	return false


func get_equipment_bonus(stat_key: String) -> int:
	var total := 0
	for slot in equipped.keys():
		var item_id: String = equipped[slot]
		if item_id != "" and item_db.has(item_id):
			total += int(item_db[item_id].get(stat_key, 0))
	return total


func get_shop_items(shop_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item_id in item_db.keys():
		var def: Dictionary = item_db[item_id]
		if str(def.get("shop", "")) == shop_id:
			result.append(def)
	result.sort_custom(func(a, b): return int(a.get("price", 0)) < int(b.get("price", 0)))
	return result


func buy_item(item_id: String) -> Dictionary:
	var def := get_item_def(item_id)
	if def.is_empty():
		return {"ok": false, "message": "Item tidak tersedia."}
	var price := int(def.get("price", 0))
	if not GameState.spend_gold(price):
		return {"ok": false, "message": "Gold tidak cukup! Butuh %d Gold." % price}
	add_item(item_id, 1, true)
	AudioManager.play_sfx("buy")
	var msg := "Membeli %s seharga %d Gold!" % [get_item_name(item_id), price]
	GameState.notify(msg, Color(1.0, 0.88, 0.45))
	return {"ok": true, "message": msg}


func to_save_dict() -> Dictionary:
	return {
		"items": items.duplicate(),
		"equipped": equipped.duplicate()
	}


func load_from_dict(data: Dictionary) -> void:
	items.clear()
	var saved_items: Dictionary = data.get("items", {})
	for k in saved_items.keys():
		var cnt := int(saved_items[k])
		if cnt > 0 and item_db.has(str(k)):
			items[str(k)] = cnt
	var saved_eq: Dictionary = data.get("equipped", {})
	for slot in equipped.keys():
		var eq_id := str(saved_eq.get(slot, ""))
		equipped[slot] = eq_id if has_item(eq_id) else ""
	inventory_changed.emit()
	equipment_changed.emit()
	if GameState:
		GameState.clamp_hp_to_max()
