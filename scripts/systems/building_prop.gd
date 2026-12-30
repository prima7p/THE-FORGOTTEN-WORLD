extends StaticBody2D

@export var building_texture: Texture2D
@export var door_enabled: bool = false
@export var door_prompt: String = "[E] Masuk Bangunan"
@export var door_target_position: Vector2 = Vector2.ZERO
@export var door_target_area_name: String = ""
@export var door_target_interior_id: String = ""


var _sway_t: float = 0.0
var _is_tree: bool = false


func _ready() -> void:
	if building_texture != null and has_node("Sprite2D"):
		$Sprite2D.texture = building_texture
	_is_tree = name.contains("Tree")
	_sway_t = randf() * TAU
	set_process(_is_tree)
	if has_node("DoorArea"):
		var door: Area2D = $DoorArea
		if door_enabled:
			door.kind = "door"
			door.prompt_label_text = door_prompt
			door.target_position = door_target_position
			door.target_area_name = door_target_area_name
			door.target_interior_id = door_target_interior_id
			door.active_enabled = true
			door.visible = true
			door.monitoring = true
			door.monitorable = true
		else:
			door.active_enabled = false
			door.visible = false
			door.monitoring = false
			door.monitorable = false


func _process(delta: float) -> void:
	if _is_tree and has_node("Sprite2D"):
		_sway_t += delta * 1.6
		$Sprite2D.skew = sin(_sway_t) * 0.032
