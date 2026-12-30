extends CharacterBody2D

signal interactable_changed(prompt_text: String)

const ANIM_SHEET_TEX: Texture2D = preload("res://assets/forge_assets/characters/hero_32px_sheet.png")

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D
@onready var interact_detector: Area2D = $InteractDetector
@onready var prompt_panel: Control = $PromptPivot/PromptPanel
@onready var prompt_label: Label = $PromptPivot/PromptPanel/PromptLabel
@onready var player_light: PointLight2D = $PlayerLight

var facing_dir: String = "down"
var is_running: bool = false
var action_lock_timer: float = 0.0
var locked_action: String = ""
var step_sfx_timer: float = 0.0
var dust_timer: float = 0.0
var nearby_interactables: Array[Node] = []
var current_target: Node = null


func _ready() -> void:
	add_to_group("player")
	_build_sprite_frames()
	prompt_panel.visible = false
	interact_detector.area_entered.connect(_on_detector_area_entered)
	interact_detector.area_exited.connect(_on_detector_area_exited)
	InventoryManager.equipment_changed.connect(_sync_player_light)
	_sync_player_light()
	_play_anim("idle")


func _build_sprite_frames() -> void:
	var sf := SpriteFrames.new()
	var dirs := ["down", "up", "left", "right"]
	var cell_w := 24
	var cell_h := 36
	var specs := [
		{"name": "idle", "cols": [0, 2], "fps": 2.4, "loop": true},
		{"name": "walk", "cols": [0, 1, 2, 3], "fps": 7.5, "loop": true},
		{"name": "run", "cols": [1, 2, 3, 0], "fps": 12.0, "loop": true},
		{"name": "attack", "cols": [1, 3, 0], "fps": 14.0, "loop": false},
		{"name": "interact", "cols": [1, 0], "fps": 8.0, "loop": false},
		{"name": "hurt", "cols": [2, 0], "fps": 9.0, "loop": false}
	]
	for spec in specs:
		var act_name: String = spec["name"]
		var cols: Array = spec["cols"]
		var fps: float = float(spec["fps"])
		var do_loop: bool = bool(spec["loop"])
		for row_i in range(dirs.size()):
			var anim_key := "%s_%s" % [act_name, dirs[row_i]]
			if not sf.has_animation(anim_key):
				sf.add_animation(anim_key)
			sf.set_animation_speed(anim_key, fps)
			sf.set_animation_loop(anim_key, do_loop)
			for col_i in cols:
				var at := AtlasTexture.new()
				at.atlas = ANIM_SHEET_TEX
				at.region = Rect2(int(col_i) * cell_w, row_i * cell_h, cell_w, cell_h)
				sf.add_frame(anim_key, at)
	anim_sprite.sprite_frames = sf


func _sync_player_light() -> void:
	if player_light == null:
		return
	var has_charm := str(InventoryManager.equipped.get("charm", "")) != ""
	player_light.texture_scale = 2.0 if has_charm else 1.15
	player_light.energy = 0.65 if has_charm else 0.28


func _play_anim(action_name: String) -> void:
	if anim_sprite == null or anim_sprite.sprite_frames == null:
		return
	var anim_key := "%s_%s" % [action_name, facing_dir]
	if anim_sprite.animation != anim_key:
		anim_sprite.play(anim_key)
	elif not anim_sprite.is_playing():
		anim_sprite.play(anim_key)


func _update_sprite_frame() -> void:
	_play_anim("idle")


func _physics_process(delta: float) -> void:
	if GameState.ui_blocking_input:
		velocity = Vector2.ZERO
		_play_anim("idle")
		prompt_panel.visible = false
		return

	if action_lock_timer > 0.0:
		action_lock_timer -= delta
		velocity = velocity.move_toward(Vector2.ZERO, 600.0 * delta)
		move_and_slide()
		_play_anim(locked_action)
		if action_lock_timer <= 0.0:
			locked_action = ""
		return

	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	is_running = Input.is_action_pressed("sprint")

	if input_vec.length() > 0.05:
		if absf(input_vec.x) > absf(input_vec.y):
			facing_dir = "right" if input_vec.x > 0.0 else "left"
		else:
			facing_dir = "down" if input_vec.y > 0.0 else "up"

		var mult := 1.48 if is_running else 1.0
		velocity = input_vec.normalized() * GameState.get_move_speed() * mult
		move_and_slide()
		_play_anim("run" if is_running else "walk")

		step_sfx_timer += delta
		var step_interval := 0.23 if is_running else 0.34
		if step_sfx_timer >= step_interval:
			step_sfx_timer = 0.0
			AudioManager.play_sfx("step", 0.14)

		if is_running:
			dust_timer += delta
			if dust_timer >= 0.12:
				dust_timer = 0.0
				_spawn_run_dust()
	else:
		velocity = Vector2.ZERO
		step_sfx_timer = 0.24
		_play_anim("idle")

	_refresh_best_interactable()


func _spawn_run_dust() -> void:
	if get_parent() == null:
		return
	var puff := ColorRect.new()
	puff.size = Vector2(3, 3)
	puff.color = Color(0.92, 0.88, 0.78, 0.7)
	puff.global_position = global_position + Vector2(randf_range(-4.0, 4.0), randf_range(-1.0, 2.0))
	puff.z_index = 2
	get_parent().add_child(puff)
	var tw := puff.create_tween()
	tw.tween_property(puff, "position:y", puff.position.y - 5.0, 0.28)
	tw.parallel().tween_property(puff, "modulate:a", 0.0, 0.28)
	tw.tween_callback(puff.queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if GameState.ui_blocking_input or action_lock_timer > 0.0:
		return
	if event.is_action_pressed("interact"):
		_refresh_best_interactable()
		if current_target != null and is_instance_valid(current_target) and current_target.has_method("interact"):
			get_viewport().set_input_as_handled()
			trigger_interact_anim()
			current_target.call("interact", self)
	elif event.is_action_pressed("attack"):
		get_viewport().set_input_as_handled()
		trigger_attack()
	elif event.is_action_pressed("test_hurt"):
		get_viewport().set_input_as_handled()
		take_damage(12)


func trigger_attack() -> void:
	locked_action = "attack"
	action_lock_timer = 0.28
	velocity = _get_facing_vector() * 28.0
	AudioManager.play_sfx("interact", 0.22)
	_play_anim("attack")
	_spawn_slash_fx()


func _spawn_slash_fx() -> void:
	if get_parent() == null:
		return
	var slash := ColorRect.new()
	var fv := _get_facing_vector()
	slash.size = Vector2(14, 4) if absf(fv.y) > 0.5 else Vector2(4, 14)
	slash.color = Color(0.95, 0.96, 1.0, 0.92)
	slash.global_position = global_position + Vector2(0, -12) + fv * 13.0 - slash.size * 0.5
	slash.z_index = 18
	get_parent().add_child(slash)
	var tw := slash.create_tween()
	tw.tween_property(slash, "position", slash.position + fv * 5.0, 0.16)
	tw.parallel().tween_property(slash, "modulate:a", 0.0, 0.16)
	tw.tween_callback(slash.queue_free)


func trigger_interact_anim() -> void:
	locked_action = "interact"
	action_lock_timer = 0.22
	_play_anim("interact")


func take_damage(raw_amount: int) -> void:
	var dmg := maxi(2, raw_amount - int(GameState.get_defense() * 0.4))
	GameState.hp = maxi(1, GameState.hp - dmg)
	GameState.stats_changed.emit()
	locked_action = "hurt"
	action_lock_timer = 0.30
	velocity = -_get_facing_vector() * 65.0
	AudioManager.play_sfx("door", 0.25)
	_play_anim("hurt")
	if anim_sprite != null:
		anim_sprite.modulate = Color(1.0, 0.45, 0.45, 1.0)
		var tw := create_tween()
		tw.tween_property(anim_sprite, "modulate", Color(1, 1, 1, 1), 0.26)
	GameState.notify("Terkena serangan (-%d HP)! Gunakan Potion atau istirahat di Inn." % dmg, Color(1.0, 0.52, 0.52))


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


func set_camera_bounds(rect_px: Rect2i, zoom_level: float = 2.0) -> void:
	if camera == null:
		return
	camera.zoom = Vector2(zoom_level, zoom_level)
	var view_w := 1280.0 / zoom_level
	var view_h := 720.0 / zoom_level
	if float(rect_px.size.x) < view_w:
		var cx := float(rect_px.position.x) + float(rect_px.size.x) * 0.5
		camera.limit_left = int(cx - view_w * 0.5)
		camera.limit_right = int(cx + view_w * 0.5)
	else:
		camera.limit_left = rect_px.position.x
		camera.limit_right = rect_px.position.x + rect_px.size.x
	if float(rect_px.size.y) < view_h:
		var cy := float(rect_px.position.y) + float(rect_px.size.y) * 0.5
		camera.limit_top = int(cy - view_h * 0.5)
		camera.limit_bottom = int(cy + view_h * 0.5)
	else:
		camera.limit_top = rect_px.position.y
		camera.limit_bottom = rect_px.position.y + rect_px.size.y
	camera.reset_smoothing()
