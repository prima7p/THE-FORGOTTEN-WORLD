extends Node

signal stats_changed
signal gold_changed(new_gold: int)
signal location_changed(area_name: String)
signal notification_requested(message: String, color: Color)
signal world_flags_changed

var base_max_hp: int = 100
var hp: int = 85
var base_attack: int = 6
var base_defense: int = 2
var base_move_speed: float = 118.0
var gold: int = 90

var current_area: String = "Ancient Village - Central Plaza"
var current_interior_id: String = ""
var ui_blocking_input: bool = false

var picked_world_items: Dictionary = {}
var welcome_contacts: Dictionary = {}
var inspected_monolith: bool = false


func _ready() -> void:
	_setup_input_actions()


func _setup_input_actions() -> void:
	_bind_keys("move_up", [KEY_W, KEY_UP])
	_bind_keys("move_down", [KEY_S, KEY_DOWN])
	_bind_keys("move_left", [KEY_A, KEY_LEFT])
	_bind_keys("move_right", [KEY_D, KEY_RIGHT])
	_bind_keys("interact", [KEY_E])
	_bind_keys("sprint", [KEY_SHIFT])
	_bind_keys("attack", [KEY_SPACE])
	_bind_keys("test_hurt", [KEY_H])
	_bind_keys("cycle_time", [KEY_T])
	_bind_keys("cycle_weather", [KEY_R])
	_bind_keys("toggle_inventory", [KEY_I, KEY_TAB])
	_bind_keys("toggle_quests", [KEY_Q, KEY_J])
	_bind_keys("pause_menu", [KEY_ESCAPE])


func _bind_keys(action_name: String, keycodes: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for kc in keycodes:
		var already_bound := false
		for ev in InputMap.action_get_events(action_name):
			if ev is InputEventKey and (ev.physical_keycode == kc or ev.keycode == kc):
				already_bound = true
				break
		if not already_bound:
			var key_ev := InputEventKey.new()
			key_ev.keycode = kc
			key_ev.physical_keycode = kc
			InputMap.action_add_event(action_name, key_ev)


func reset_for_new_game() -> void:
	base_max_hp = 100
	hp = 85
	gold = 90
	current_area = "Ancient Village - Central Plaza"
	current_interior_id = ""
	ui_blocking_input = false
	picked_world_items.clear()
	welcome_contacts.clear()
	inspected_monolith = false
	stats_changed.emit()
	gold_changed.emit(gold)


func get_max_hp() -> int:
	var bonus := 0
	if InventoryManager:
		bonus = InventoryManager.get_equipment_bonus("bonus_max_hp")
	return base_max_hp + bonus


func get_attack() -> int:
	var bonus := 0
	if InventoryManager:
		bonus = InventoryManager.get_equipment_bonus("attack")
	return base_attack + bonus


func get_defense() -> int:
	var bonus := 0
	if InventoryManager:
		bonus = InventoryManager.get_equipment_bonus("defense")
	return base_defense + bonus


func get_move_speed() -> float:
	var bonus := 0
	if InventoryManager:
		bonus = InventoryManager.get_equipment_bonus("speed_bonus")
	return base_move_speed + float(bonus)


func clamp_hp_to_max() -> void:
	var m := get_max_hp()
	if hp > m:
		hp = m
	stats_changed.emit()


func heal(amount: int) -> int:
	var old_hp := hp
	hp = mini(get_max_hp(), hp + amount)
	var gained := hp - old_hp
	stats_changed.emit()
	return gained


func full_heal() -> void:
	hp = get_max_hp()
	stats_changed.emit()


func add_gold(amount: int) -> void:
	gold = maxi(0, gold + amount)
	gold_changed.emit(gold)
	stats_changed.emit()


func spend_gold(amount: int) -> bool:
	if gold < amount:
		return false
	gold -= amount
	gold_changed.emit(gold)
	stats_changed.emit()
	return true


func set_area_name(new_area: String) -> void:
	if current_area != new_area:
		current_area = new_area
		location_changed.emit(current_area)


func notify(message: String, color: Color = Color(0.95, 0.9, 0.65)) -> void:
	notification_requested.emit(message, color)


func mark_world_item_picked(spawn_id: String) -> void:
	picked_world_items[spawn_id] = true
	world_flags_changed.emit()


func is_world_item_picked(spawn_id: String) -> bool:
	return picked_world_items.get(spawn_id, false)


func register_welcome_contact(contact_id: String) -> void:
	if contact_id == "" or contact_id == "elder":
		return
	if not welcome_contacts.has(contact_id):
		welcome_contacts[contact_id] = true
		world_flags_changed.emit()
		if QuestManager:
			QuestManager.refresh_all_quests()


func get_welcome_contact_count() -> int:
	return welcome_contacts.size()


func mark_monolith_inspected() -> void:
	if not inspected_monolith:
		inspected_monolith = true
		world_flags_changed.emit()
		notify("Prasasti Rune Kuno tercatat dalam jurnal petualangan!", Color(0.48, 0.95, 1.0))
		if QuestManager:
			QuestManager.refresh_all_quests()


func to_save_dict() -> Dictionary:
	return {
		"hp": hp,
		"base_max_hp": base_max_hp,
		"gold": gold,
		"current_area": current_area,
		"current_interior_id": current_interior_id,
		"picked_world_items": picked_world_items.duplicate(),
		"welcome_contacts": welcome_contacts.duplicate(),
		"inspected_monolith": inspected_monolith
	}


func load_from_dict(data: Dictionary) -> void:
	base_max_hp = int(data.get("base_max_hp", 100))
	gold = int(data.get("gold", 90))
	current_area = str(data.get("current_area", "Ancient Village - Central Plaza"))
	current_interior_id = str(data.get("current_interior_id", ""))
	picked_world_items = data.get("picked_world_items", {}).duplicate()
	welcome_contacts = data.get("welcome_contacts", {}).duplicate()
	inspected_monolith = bool(data.get("inspected_monolith", false))
	hp = clampi(int(data.get("hp", 85)), 1, get_max_hp())
	stats_changed.emit()
	gold_changed.emit(gold)
	location_changed.emit(current_area)
	world_flags_changed.emit()
