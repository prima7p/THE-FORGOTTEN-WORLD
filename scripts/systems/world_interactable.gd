extends Area2D

# Supports: "pickup", "quest_board", "door", "monolith", "well", "sign", "npc_proxy"
@export var kind: String = "sign"
@export var prompt_label_text: String = "[E] Periksa"
@export var title_text: String = "Objek Kuno"
@export_multiline var message_text: String = ""

# Pickup properties
@export var spawn_id: String = ""
@export var item_id: String = ""
@export var item_amount: int = 1

# Door properties
@export var target_position: Vector2 = Vector2.ZERO
@export var target_area_name: String = ""
@export var target_interior_id: String = ""

var float_phase: float = 0.0
var base_sprite_y: float = 0.0
var visual_sprite: Sprite2D = null
var active_enabled: bool = true


func _ready() -> void:
	add_to_group("interactable")
	if has_node("Sprite2D"):
		visual_sprite = $Sprite2D
		base_sprite_y = visual_sprite.position.y
	float_phase = randf() * TAU

	if kind == "pickup":
		add_to_group("world_pickups")
		if item_id != "" and visual_sprite != null:
			var def := InventoryManager.get_item_def(item_id)
			var icon_path := str(def.get("icon", ""))
			if icon_path != "" and ResourceLoader.exists(icon_path):
				visual_sprite.texture = load(icon_path)
		sync_pickup_visibility()


func _process(delta: float) -> void:
	if kind == "pickup" and active_enabled and visual_sprite != null:
		float_phase += delta * 3.2
		visual_sprite.position.y = base_sprite_y + sin(float_phase) * 2.2


func sync_pickup_visibility() -> void:
	if kind != "pickup":
		return
	var picked := (spawn_id != "" and GameState.is_world_item_picked(spawn_id))
	active_enabled = not picked
	visible = not picked
	monitoring = not picked
	monitorable = not picked


func is_interaction_enabled() -> bool:
	if has_meta("owner_npc"):
		return true
	return active_enabled and visible


func get_interaction_prompt() -> String:
	if has_meta("owner_npc"):
		var npc: Node = get_meta("owner_npc")
		if is_instance_valid(npc) and npc.has_method("get_interaction_prompt"):
			return str(npc.call("get_interaction_prompt"))
	if kind == "pickup" and item_id != "":
		return "[E] Ambil: %s" % InventoryManager.get_item_name(item_id)
	return prompt_label_text


func interact(player: Node) -> void:
	if has_meta("owner_npc"):
		var npc: Node = get_meta("owner_npc")
		if is_instance_valid(npc) and npc.has_method("interact"):
			npc.call("interact", player)
		return

	match kind:
		"pickup":
			_handle_pickup()
		"quest_board":
			AudioManager.play_sfx("interact")
			GameState.register_welcome_contact("quest_board")
			var ui_root := get_tree().get_first_node_in_group("ui_root")
			if ui_root != null and ui_root.has_method("open_quest_board_dialogue"):
				ui_root.call("open_quest_board_dialogue")
		"door":
			AudioManager.play_sfx("door")
			var world := get_tree().get_first_node_in_group("world_controller")
			if world != null and world.has_method("use_door_transition"):
				world.call("use_door_transition", target_position, target_area_name, target_interior_id)
		"monolith":
			AudioManager.play_sfx("interact")
			GameState.mark_monolith_inspected()
			var ui_root := get_tree().get_first_node_in_group("ui_root")
			if ui_root != null and ui_root.has_method("open_simple_message"):
				ui_root.call("open_simple_message", title_text, message_text)
		"well", "sign":
			AudioManager.play_sfx("interact")
			var ui_root := get_tree().get_first_node_in_group("ui_root")
			if ui_root != null and ui_root.has_method("open_simple_message"):
				ui_root.call("open_simple_message", title_text, message_text)


func _handle_pickup() -> void:
	if not active_enabled:
		return
	if spawn_id != "":
		GameState.mark_world_item_picked(spawn_id)
	if item_id != "":
		InventoryManager.add_item(item_id, item_amount, false)
	AudioManager.play_sfx("pickup")
	sync_pickup_visibility()
