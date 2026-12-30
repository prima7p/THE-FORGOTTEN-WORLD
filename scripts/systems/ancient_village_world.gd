extends Node2D

signal environment_status_changed(time_str: String, weather_str: String)

const OUTDOOR_CAMERA_BOUNDS := Rect2i(0, 0, 1344, 832)
const INTERIOR_BOUNDS := {
	"inn": Rect2i(112, 1072, 336, 272),
	"blacksmith": Rect2i(464, 1072, 320, 272),
	"elder_house": Rect2i(784, 1072, 304, 272)
}

const WEATHER_MODES := ["Cerah", "Berangin", "Hujan Ringan"]

@onready var player: CharacterBody2D = $Entities/Player
@onready var game_ui: CanvasLayer = $GameUI

var _fx_time: float = 0.0
var _hud_sync_timer: float = 0.0

# Day/Night Cycle (0.0 .. 24.0 hours; starts at crisp sunny morning 09:30)
var time_of_day: float = 9.5
var time_speed_hours_per_sec: float = 0.06  # ~6.5 min full day cycle, or press [T] anytime!
var weather_index: int = 0

var _canvas_mod: CanvasModulate = null
var _fireflies: Array[Dictionary] = []
var _petals: Array[Dictionary] = []
var _wind_streaks: Array[Dictionary] = []
var _rain_drops: Array[Dictionary] = []
var _rain_layer: Node2D = null


func _ready() -> void:
	add_to_group("world_controller")
	AudioManager.play_bgm()
	_setup_live_village_atmosphere()

	if SaveManager.pending_load_on_world_ready and SaveManager.has_save_file():
		SaveManager.pending_load_on_world_ready = false
		SaveManager.load_game(true)
	else:
		_apply_camera_for_current_state()
		GameState.notify("Selamat datang di Ancient Village! [E] Interaksi, [Shift] Lari, [Space] Serang, [T] Siang/Malam, [R] Cuaca.", Color(0.98, 0.9, 0.55))

	_apply_day_night_lighting()
	_emit_env_status()


func _unhandled_input(event: InputEvent) -> void:
	if GameState.ui_blocking_input:
		return
	if event.is_action_pressed("cycle_time"):
		get_viewport().set_input_as_handled()
		cycle_time_preset()
	elif event.is_action_pressed("cycle_weather"):
		get_viewport().set_input_as_handled()
		cycle_weather()


func cycle_time_preset() -> String:
	# Jump cleanly between Morning (09:30) -> Sunset (17:45) -> Night (22:00) -> Dawn (06:00)
	if time_of_day < 15.0:
		time_of_day = 17.75
	elif time_of_day < 20.0:
		time_of_day = 22.0
	elif time_of_day >= 20.0 or time_of_day < 5.0:
		time_of_day = 6.0
	else:
		time_of_day = 9.5
	_apply_day_night_lighting()
	_emit_env_status()
	AudioManager.play_sfx("interact")
	var label := get_time_label()
	GameState.notify("Waktu Desa: " + label, Color(0.98, 0.88, 0.52))
	return label


func cycle_weather() -> String:
	weather_index = (weather_index + 1) % WEATHER_MODES.size()
	_apply_day_night_lighting()
	_emit_env_status()
	AudioManager.play_sfx("interact")
	var wname: String = WEATHER_MODES[weather_index]
	GameState.notify("Cuaca Desa: " + wname, Color(0.62, 0.9, 1.0))
	return wname


func get_time_label() -> String:
	var h := int(floor(time_of_day)) % 24
	var m := int(floor((time_of_day - floor(time_of_day)) * 60.0))
	var phase := "Siang"
	if h >= 5 and h < 8:
		phase = "Fajar"
	elif h >= 8 and h < 16:
		phase = "Pagi/Siang"
	elif h >= 16 and h < 19:
		phase = "Senja"
	else:
		phase = "Malam"
	return "%02d:%02d (%s)" % [h, m, phase]


func get_weather_label() -> String:
	return WEATHER_MODES[weather_index]


func _emit_env_status() -> void:
	environment_status_changed.emit(get_time_label(), get_weather_label())


func _setup_live_village_atmosphere() -> void:
	_canvas_mod = CanvasModulate.new()
	_canvas_mod.name = "DayNightModulate"
	_canvas_mod.color = Color(0.96, 0.96, 0.98, 1.0)
	add_child(_canvas_mod)

	var fx_layer := Node2D.new()
	fx_layer.name = "LiveAtmosphereFX"
	fx_layer.z_index = 40
	add_child(fx_layer)

	var glow_tex: Texture2D = load("res://assets/sprites/light_glow.png")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4040

	# 1. Floating Golden Fireflies (Village) & Mystic Cyan Spores (Ancient Forest)
	for i in range(46):
		var sp := Sprite2D.new()
		sp.texture = glow_tex
		var is_forest := i >= 26
		var sc := rng.randf_range(0.16, 0.34)
		sp.scale = Vector2(sc, sc)
		sp.modulate = Color(0.38, 0.96, 1.0, 0.72) if is_forest else Color(1.0, 0.88, 0.45, 0.72)
		var bx := rng.randf_range(990.0, 1300.0) if is_forest else rng.randf_range(70.0, 885.0)
		var by := rng.randf_range(70.0, 780.0)
		sp.position = Vector2(bx, by)
		fx_layer.add_child(sp)
		_fireflies.append({
			"node": sp,
			"base": Vector2(bx, by),
			"phase": rng.randf() * TAU,
			"speed": rng.randf_range(0.8, 1.7),
			"amp_x": rng.randf_range(12.0, 28.0),
			"amp_y": rng.randf_range(8.0, 22.0),
			"is_forest": is_forest
		})

	# 2. Falling Leaves & Drifting Flower Petals
	var petal_colors := [
		Color(1.0, 0.84, 0.88, 0.82),
		Color(1.0, 0.94, 0.68, 0.82),
		Color(0.56, 0.9, 0.58, 0.8),
		Color(0.95, 0.68, 0.36, 0.78)
	]
	for _p in range(28):
		var pt := ColorRect.new()
		pt.size = Vector2(3, 2)
		pt.color = petal_colors[rng.randi() % petal_colors.size()]
		pt.position = Vector2(rng.randf_range(0.0, 1344.0), rng.randf_range(0.0, 832.0))
		fx_layer.add_child(pt)
		_petals.append({
			"node": pt,
			"vx": rng.randf_range(16.0, 32.0),
			"vy": rng.randf_range(10.0, 20.0),
			"phase": rng.randf() * TAU
		})

	# 3. Wind Streak Gusts
	for _w in range(14):
		var ws := ColorRect.new()
		ws.size = Vector2(rng.randf_range(22.0, 44.0), 1.5)
		ws.color = Color(0.94, 0.98, 1.0, 0.22)
		ws.position = Vector2(rng.randf_range(0.0, 1344.0), rng.randf_range(40.0, 800.0))
		fx_layer.add_child(ws)
		_wind_streaks.append({
			"node": ws,
			"vx": rng.randf_range(95.0, 165.0),
			"phase": rng.randf() * TAU
		})

	# 4. Pixel Rain Layer (active when weather == "Hujan Ringan")
	_rain_layer = Node2D.new()
	_rain_layer.name = "RainLayer"
	_rain_layer.z_index = 45
	_rain_layer.visible = false
	add_child(_rain_layer)
	for _r in range(85):
		var drop := ColorRect.new()
		drop.size = Vector2(1.5, rng.randf_range(7.0, 12.0))
		drop.rotation = 0.16
		drop.color = Color(0.72, 0.88, 1.0, 0.55)
		drop.position = Vector2(rng.randf_range(0.0, 1344.0), rng.randf_range(0.0, 832.0))
		_rain_layer.add_child(drop)
		_rain_drops.append({
			"node": drop,
			"vx": -36.0,
			"vy": rng.randf_range(230.0, 310.0)
		})


func _apply_day_night_lighting() -> void:
	if _canvas_mod == null:
		return
	# Interiors stay cozy warm regardless of outdoor night/rain
	if GameState.current_interior_id != "":
		_canvas_mod.color = Color(0.92, 0.88, 0.84, 1.0)
		if _rain_layer != null:
			_rain_layer.visible = false
		_set_village_lights_mult(1.0)
		return

	var h := fmod(time_of_day, 24.0)
	var col := Color(0.98, 0.98, 0.96, 1.0)
	var light_mult := 0.35

	if h >= 5.0 and h < 8.0:
		var t := (h - 5.0) / 3.0
		col = Color(0.52, 0.50, 0.68, 1.0).lerp(Color(0.98, 0.95, 0.90, 1.0), t)
		light_mult = lerpf(1.15, 0.35, t)
	elif h >= 8.0 and h < 16.0:
		col = Color(0.98, 0.98, 0.95, 1.0)
		light_mult = 0.32
	elif h >= 16.0 and h < 19.0:
		var t := (h - 16.0) / 3.0
		col = Color(0.98, 0.96, 0.92, 1.0).lerp(Color(0.92, 0.66, 0.56, 1.0), t)
		light_mult = lerpf(0.35, 1.15, t)
	elif h >= 19.0 and h < 21.0:
		var t := (h - 19.0) / 2.0
		col = Color(0.92, 0.66, 0.56, 1.0).lerp(Color(0.36, 0.40, 0.58, 1.0), t)
		light_mult = lerpf(1.15, 1.45, t)
	else:
		col = Color(0.36, 0.40, 0.58, 1.0)
		light_mult = 1.45

	# Rainy weather cools the sky slightly
	if weather_index == 2:
		col = col.lerp(Color(0.58, 0.66, 0.78, 1.0), 0.28)
		light_mult = maxf(light_mult, 0.85)

	_canvas_mod.color = col
	_set_village_lights_mult(light_mult)

	if _rain_layer != null:
		_rain_layer.visible = (weather_index == 2)


func _set_village_lights_mult(mult: float) -> void:
	for node in get_tree().get_nodes_in_group("village_lights"):
		if node is PointLight2D:
			var pl := node as PointLight2D
			if not pl.has_meta("base_energy"):
				pl.set_meta("base_energy", pl.energy)
			pl.set_meta("cycle_mult", mult)
			pl.energy = float(pl.get_meta("base_energy")) * mult


func _process(delta: float) -> void:
	_fx_time += delta
	time_of_day = fmod(time_of_day + time_speed_hours_per_sec * delta, 24.0)
	_hud_sync_timer += delta
	if _hud_sync_timer >= 0.4:
		_hud_sync_timer = 0.0
		_apply_day_night_lighting()
		_emit_env_status()

	var is_night_or_dusk := (time_of_day >= 17.0 or time_of_day < 6.5)
	var wind_mult := 2.4 if weather_index == 1 else (1.4 if weather_index == 2 else 1.0)

	# Fireflies & Forest Spores
	for ff in _fireflies:
		var sp: Sprite2D = ff["node"]
		var ph := _fx_time * float(ff["speed"]) + float(ff["phase"])
		var base: Vector2 = ff["base"]
		sp.position = Vector2(
			base.x + sin(ph) * float(ff["amp_x"]),
			base.y + cos(ph * 0.85) * float(ff["amp_y"])
		)
		var base_vis := 0.85 if (is_night_or_dusk or bool(ff["is_forest"])) else 0.35
		sp.modulate.a = base_vis * (0.35 + (sin(ph * 2.2) * 0.5 + 0.5) * 0.65)

	# Falling Leaves & Petals
	for pt_info in _petals:
		var pt: ColorRect = pt_info["node"]
		pt.position.x += float(pt_info["vx"]) * wind_mult * delta
		pt.position.y += (float(pt_info["vy"]) + sin(_fx_time * 2.3 + float(pt_info["phase"])) * 7.0) * delta
		if pt.position.x > 1344.0:
			pt.position.x = 0.0
		if pt.position.y > 832.0:
			pt.position.y = 0.0

	# Wind Streaks (strongest in "Berangin" mode)
	for ws_info in _wind_streaks:
		var ws: ColorRect = ws_info["node"]
		ws.visible = (GameState.current_interior_id == "") and (weather_index == 1 or sin(_fx_time * 0.6 + float(ws_info["phase"])) > 0.35)
		if ws.visible:
			ws.position.x += float(ws_info["vx"]) * (1.5 if weather_index == 1 else 0.8) * delta
			ws.modulate.a = 0.38 if weather_index == 1 else 0.16
			if ws.position.x > 1360.0:
				ws.position.x = -50.0

	# Raindrops
	if _rain_layer != null and _rain_layer.visible:
		for rd in _rain_drops:
			var drop: ColorRect = rd["node"]
			drop.position.x += float(rd["vx"]) * delta
			drop.position.y += float(rd["vy"]) * delta
			if drop.position.y > 832.0:
				drop.position.y = -12.0
				drop.position.x = randf_range(0.0, 1344.0)
			elif drop.position.x < 0.0:
				drop.position.x = 1344.0

	if player == null or GameState.current_interior_id != "":
		return
	var pos := player.global_position
	if pos.x >= 992.0:
		GameState.set_area_name("Ancient Forest - Sacred Outskirts")
	elif pos.x >= 896.0:
		GameState.set_area_name("Ancient Village - Wooden River Bridge")
	elif pos.y >= 675.0 and pos.x >= 460.0 and pos.x <= 680.0:
		GameState.set_area_name("Ancient Village - South Entrance Gate")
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
		GameState.set_area_name("Ancient Village - Central Fountain Plaza")


func use_door_transition(target_pos: Vector2, area_name: String, interior_id: String) -> void:
	if player == null:
		return
	GameState.current_interior_id = interior_id
	if area_name != "":
		GameState.set_area_name(area_name)
	player.global_position = target_pos
	player.velocity = Vector2.ZERO
	_apply_camera_for_current_state()
	_apply_day_night_lighting()
	if game_ui != null and game_ui.has_method("play_transition_flash"):
		game_ui.call("play_transition_flash")


func sync_after_load() -> void:
	_apply_camera_for_current_state()
	_apply_day_night_lighting()
	for node in get_tree().get_nodes_in_group("world_pickups"):
		if node.has_method("sync_pickup_visibility"):
			node.call("sync_pickup_visibility")


func _apply_camera_for_current_state() -> void:
	if player == null or not player.has_method("set_camera_bounds"):
		return
	var iid := GameState.current_interior_id
	if iid != "" and INTERIOR_BOUNDS.has(iid):
		player.call("set_camera_bounds", INTERIOR_BOUNDS[iid], 3.0)
	else:
		GameState.current_interior_id = ""
		player.call("set_camera_bounds", OUTDOOR_CAMERA_BOUNDS, 2.0)
