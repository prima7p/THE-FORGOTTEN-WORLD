extends CharacterBody2D

signal interactable_changed(prompt_text: String)

@onready var sprite: Sprite2D = $Sprite2D
@onready var camera: Camera2D = $Camera2D
@onready var interact_detector: Area2D = $InteractDetector
@onready var prompt_panel: Control = $PromptPivot/PromptPanel
@onready var prompt_label: Label = $PromptPivot/PromptPanel/PromptLabel

var facing_dir: String = "down"
var anim_timer: float = 0.0
var anim_step: int = 0
var step_sfx_timer: float = 0.0
var nearby_interactables: Array[Node] = []
var current_target: Node = null


func _ready() -> void:
	add_to_group("player")
	prompt_panel.visible = false
	interact_detector.area_entered.connect(_on_detector_area_entered)
	interact_detector.area_exited.connect(_on_detector_area_exited)
	_update_sprite_frame()


func _physics_process(delta: float) -> void:
	if GameState.ui_blocking_input:
		velocity = Vector2.ZERO
		anim_step = 0
		_update_sprite_frame()
		prompt_panel.visible = false
		return

	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_vec.length() > 0.05:
		if absf(input_vec.x) > absf(input_vec.y):
			facing_dir = "right" if input_vec.x > 0.0 else "left"
		else:
			facing_dir = "down" if input_vec.y > 0.0 else "up"

		velocity = input_vec.normalized() * GameState.get_move_speed()
		move_and_slide()

		anim_timer += delta
		if anim_timer >= 0.14:
			anim_timer = 0.0
			anim_step = (anim_step + 1) % 4
			_update_sprite_frame()

		step_sfx_timer += delta
		if step_sfx_timer >= 0.34:
			step_sfx_timer = 0.0
			AudioManager.play_sfx("step", 0.12)
	else:
		velocity = Vector2.ZERO
		anim_timer = 0.0
		step_sfx_timer = 0.25
		if anim_step != 0:
			anim_step = 0
			_update_sprite_frame()

	_refresh_best_interactable()


func _unhandled_input(event: InputEvent) -> void:
	if GameState.ui_blocking_input:
		return
	if event.is_action_pressed("interact"):
		_refresh_best_interactable()
		if current_target != null and is_instance_valid(current_target) and current_target.has_method("interact"):
			get_viewport().set_input_as_handled()
			current_target.call("interact", self)


func _update_sprite_frame() -> void:
	if sprite == null:
		return
	var row := 0
	match facing_dir:
		"down":
			row = 0
		"up":
			row = 1
		"left":
			row = 2
		"right":
			row = 3
	sprite.frame = row * 4 + anim_step


func _on_detector_area_entered(area: Area2D) -> void:
	if area.is_in_group("interactable") and not nearby_interactables.has(area):
		nearby_interactables.append(area)
		_refresh_best_interactable()


func _on_detector_area_exited(area: Area2D) -> void:
	if nearby_interactables.has(area):
		nearby_interactables.erase(area)
		_refresh_best_interactable()


func _refresh_best_interactable() -> void:
	var best: Node = null
	var best_dist := INF
	var forward_bias := _get_facing_vector() * 10.0

	for i in range(nearby_interactables.size() - 1, -1, -1):
		var candidate := nearby_interactables[i]
		if not is_instance_valid(candidate) or not candidate.is_visible_in_tree():
			nearby_interactables.remove_at(i)
			continue
		if candidate.has_method("is_interaction_enabled") and not candidate.call("is_interaction_enabled"):
			continue
		if candidate is Node2D:
			var d := (global_position + forward_bias).distance_squared_to((candidate as Node2D).global_position)
			if d < best_dist:
				best_dist = d
				best = candidate

	current_target = best
	if current_target != null and not GameState.ui_blocking_input:
		var prompt_str := "[E] Interaksi"
		if current_target.has_method("get_interaction_prompt"):
			prompt_str = str(current_target.call("get_interaction_prompt"))
		prompt_label.text = prompt_str
		prompt_panel.visible = true
		interactable_changed.emit(prompt_str)
	else:
		prompt_panel.visible = false
		interactable_changed.emit("")


func _get_facing_vector() -> Vector2:
	match facing_dir:
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
		_:
			return Vector2.DOWN


func set_camera_bounds(rect_px: Rect2i) -> void:
	if camera == null:
		return
	camera.limit_left = rect_px.position.x
	camera.limit_top = rect_px.position.y
	camera.limit_right = rect_px.position.x + rect_px.size.x
	camera.limit_bottom = rect_px.position.y + rect_px.size.y
	camera.reset_smoothing()
