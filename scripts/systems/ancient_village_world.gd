extends Node2D

const OUTDOOR_CAMERA_BOUNDS := Rect2i(0, 0, 1344, 832)
const INTERIOR_BOUNDS := {
	"inn": Rect2i(112, 1072, 336, 272),
	"blacksmith": Rect2i(464, 1072, 320, 272),
	"elder_house": Rect2i(784, 1072, 304, 272)
}

@onready var player: CharacterBody2D = $Entities/Player
@onready var game_ui: CanvasLayer = $GameUI

var _fx_time: float = 0.0
var _fireflies: Array[Dictionary] = []
var _petals: Array[Dictionary] = []


func _ready() -> void:
	add_to_group("world_controller")
	AudioManager.play_bgm()
	_setup_live_village_atmosphere()

	if SaveManager.pending_load_on_world_ready and SaveManager.has_save_file():
		SaveManager.pending_load_on_world_ready = false
		SaveManager.load_game(true)
	else:
		_apply_camera_for_current_state()
		GameState.notify("Selamat datang di Ancient Village! Tekan [E] untuk bicara dengan Elder Aldric.", Color(0.98, 0.9, 0.55))


func _setup_live_village_atmosphere() -> void:
	# Cozy golden-twilight color grading so lamps & mystic forest glow naturally
	var cm := CanvasModulate.new()
	cm.name = "TwilightAtmosphere"
	cm.color = Color(0.86, 0.84, 0.92, 1.0)
	add_child(cm)

	var fx_layer := Node2D.new()
	fx_layer.name = "LiveAtmosphereFX"
	fx_layer.z_index = 40
	add_child(fx_layer)

	var glow_tex: Texture2D = load("res://assets/sprites/light_glow.png")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4040

	# Floating golden fireflies across Ancient Village & cyan spores in Ancient Forest
	for i in range(44):
		var sp := Sprite2D.new()
		sp.texture = glow_tex
		var is_forest := i >= 26
		var sc := rng.randf_range(0.18, 0.36)
		sp.scale = Vector2(sc, sc)
		sp.modulate = Color(0.38, 0.96, 1.0, 0.72) if is_forest else Color(1.0, 0.88, 0.45, 0.72)
		var bx := rng.randf_range(990.0, 1300.0) if is_forest else rng.randf_range(80.0, 880.0)
		var by := rng.randf_range(80.0, 760.0)
		sp.position = Vector2(bx, by)
		fx_layer.add_child(sp)
		_fireflies.append({
			"node": sp,
			"base": Vector2(bx, by),
			"phase": rng.randf() * TAU,
			"speed": rng.randf_range(0.8, 1.7),
			"amp_x": rng.randf_range(12.0, 28.0),
			"amp_y": rng.randf_range(8.0, 22.0)
		})

	# Soft drifting flower petals / leaves in the village breeze
	var petal_colors := [
		Color(1.0, 0.86, 0.88, 0.75),
		Color(1.0, 0.95, 0.72, 0.75),
		Color(0.68, 0.95, 0.74, 0.7)
	]
	for _p in range(18):
		var pt := ColorRect.new()
		pt.size = Vector2(2, 2)
		pt.color = petal_colors[rng.randi() % petal_colors.size()]
		pt.position = Vector2(rng.randf_range(0.0, 1344.0), rng.randf_range(0.0, 832.0))
		fx_layer.add_child(pt)
		_petals.append({
			"node": pt,
			"vx": rng.randf_range(14.0, 28.0),
			"vy": rng.randf_range(8.0, 18.0),
			"phase": rng.randf() * TAU
		})


func _process(delta: float) -> void:
	_fx_time += delta
	for ff in _fireflies:
		var sp: Sprite2D = ff["node"]
		var ph := _fx_time * float(ff["speed"]) + float(ff["phase"])
		var base: Vector2 = ff["base"]
		sp.position = Vector2(
			base.x + sin(ph) * float(ff["amp_x"]),
			base.y + cos(ph * 0.85) * float(ff["amp_y"])
		)
		sp.modulate.a = 0.25 + (sin(ph * 2.2) * 0.5 + 0.5) * 0.7

	for pt_info in _petals:
		var pt: ColorRect = pt_info["node"]
		pt.position.x += float(pt_info["vx"]) * delta
		pt.position.y += (float(pt_info["vy"]) + sin(_fx_time * 2.0 + float(pt_info["phase"])) * 6.0) * delta
		if pt.position.x > 1344.0:
			pt.position.x = 0.0
		if pt.position.y > 832.0:
			pt.position.y = 0.0

	if player == null or GameState.current_interior_id != "":
		return
	var pos := player.global_position
	if pos.x >= 992.0:
		GameState.set_area_name("Ancient Forest - Sacred Outskirts")
	elif pos.x >= 896.0:
		GameState.set_area_name("Ancient Village - Wooden River Bridge")
	elif pos.y < 265.0 and pos.x >= 490.0:
		GameState.set_area_name("Ancient Village - Moonlight Hearth Inn")
	elif pos.y < 265.0 and pos.x < 490.0:
		GameState.set_area_name("Ancient Village - Ironforge Smithy")
	elif pos.y > 470.0 and pos.x >= 610.0 and pos.x < 896.0:
		GameState.set_area_name("Ancient Village - Traditional Market")
	elif pos.x < 350.0:
		GameState.set_area_name("Ancient Village - Residential Lane")
	elif pos.y > 480.0 and pos.x >= 350.0 and pos.x < 610.0:
		GameState.set_area_name("Ancient Village - Flower Garden Square")
	else:
		GameState.set_area_name("Ancient Village - Central Well Plaza")


func use_door_transition(target_pos: Vector2, area_name: String, interior_id: String) -> void:
	if player == null:
		return
	GameState.current_interior_id = interior_id
	if area_name != "":
		GameState.set_area_name(area_name)
	player.global_position = target_pos
	player.velocity = Vector2.ZERO
	_apply_camera_for_current_state()
	if game_ui != null and game_ui.has_method("play_transition_flash"):
		game_ui.call("play_transition_flash")


func sync_after_load() -> void:
	_apply_camera_for_current_state()
	for node in get_tree().get_nodes_in_group("world_pickups"):
		if node.has_method("sync_pickup_visibility"):
			node.call("sync_pickup_visibility")


func _apply_camera_for_current_state() -> void:
	if player == null or not player.has_method("set_camera_bounds"):
		return
	var iid := GameState.current_interior_id
	if iid != "" and INTERIOR_BOUNDS.has(iid):
		player.call("set_camera_bounds", INTERIOR_BOUNDS[iid])
	else:
		GameState.current_interior_id = ""
		player.call("set_camera_bounds", OUTDOOR_CAMERA_BOUNDS)
