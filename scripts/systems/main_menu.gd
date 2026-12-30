extends Control

const WORLD_SCENE_PATH := "res://scenes/world/AncientVillage.tscn"

@onready var bg_art: TextureRect = $BackgroundArt
@onready var main_card: PanelContainer = $CenterContainer/MainCard
@onready var btn_new_game: Button = $CenterContainer/MainCard/VBox/BtnNewGame
@onready var btn_continue: Button = $CenterContainer/MainCard/VBox/BtnContinue
@onready var btn_help: Button = $CenterContainer/MainCard/VBox/BtnHelp
@onready var btn_quit: Button = $CenterContainer/MainCard/VBox/BtnQuit
@onready var help_box: PanelContainer = $CenterContainer/MainCard/VBox/HelpBox
@onready var status_label: Label = $CenterContainer/MainCard/VBox/StatusLabel

var _anim_t: float = 0.0
var _fireflies: Array[Dictionary] = []
var _stars: Array[Dictionary] = []


func _ready() -> void:
	GameState.ui_blocking_input = false
	AudioManager.play_bgm()
	main_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.06, 0.08, 0.13, 0.78), Color(0.92, 0.78, 0.4), 3, 22))
	help_box.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.12, 0.14, 0.21, 0.95), Color(0.45, 0.68, 0.78), 1, 12))

	UIThemeHelper.style_button(btn_new_game, Color(0.45, 0.85, 0.58))
	UIThemeHelper.style_button(btn_continue, Color(0.88, 0.74, 0.38))
	UIThemeHelper.style_button(btn_help, Color(0.48, 0.74, 0.92))
	UIThemeHelper.style_button(btn_quit, Color(0.82, 0.42, 0.44))

	var has_save := SaveManager.has_save_file()
	btn_continue.disabled = not has_save
	if has_save:
		status_label.text = "File Save ditemukan (JSON siap dimuat)."
	else:
		status_label.text = "Mulai petualangan baru di Ancient Village!"

	btn_new_game.pressed.connect(_on_new_game_pressed)
	btn_continue.pressed.connect(_on_continue_pressed)
	btn_help.pressed.connect(_on_help_pressed)
	btn_quit.pressed.connect(_on_quit_pressed)
	btn_new_game.grab_focus()
	_setup_live_atmosphere()


func _setup_live_atmosphere() -> void:
	var fx_layer := Control.new()
	fx_layer.name = "AtmosphereFX"
	fx_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fx_layer)
	move_child(fx_layer, 2)

	var glow_tex: Texture2D = load("res://assets/sprites/light_glow.png")
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026

	# Twinkling stars in upper twilight sky
	for _i in range(28):
		var st := ColorRect.new()
		var sz := rng.randf_range(2.0, 4.0)
		st.size = Vector2(sz, sz)
		st.position = Vector2(rng.randf_range(20.0, 1260.0), rng.randf_range(16.0, 220.0))
		st.color = Color(0.95, 0.96, 1.0, 0.8)
		st.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fx_layer.add_child(st)
		_stars.append({
			"node": st,
			"phase": rng.randf() * TAU,
			"speed": rng.randf_range(1.2, 3.0)
		})

	# Warm golden fireflies (left/village) & mystic cyan fireflies (right/ancient forest)
	for i in range(22):
		var sp := TextureRect.new()
		sp.texture = glow_tex
		sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		var is_cyan := i >= 12
		var base_sz := rng.randf_range(16.0, 30.0)
		sp.size = Vector2(base_sz, base_sz)
		sp.modulate = Color(0.42, 0.95, 1.0, 0.75) if is_cyan else Color(1.0, 0.88, 0.46, 0.75)
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bx := rng.randf_range(860.0, 1230.0) if is_cyan else rng.randf_range(40.0, 420.0)
		var by := rng.randf_range(240.0, 640.0)
		sp.position = Vector2(bx, by)
		fx_layer.add_child(sp)
		_fireflies.append({
			"node": sp,
			"base": Vector2(bx, by),
			"phase": rng.randf() * TAU,
			"speed": rng.randf_range(0.65, 1.45),
			"amp_x": rng.randf_range(14.0, 34.0),
			"amp_y": rng.randf_range(10.0, 26.0)
		})


func _process(delta: float) -> void:
	_anim_t += delta
	if bg_art != null:
		bg_art.pivot_offset = bg_art.size * 0.5
		var s := 1.03 + sin(_anim_t * 0.25) * 0.02
		bg_art.scale = Vector2(s, s)

	for st_info in _stars:
		var node: ColorRect = st_info["node"]
		var a := 0.25 + (sin(_anim_t * float(st_info["speed"]) + float(st_info["phase"])) * 0.5 + 0.5) * 0.7
		node.modulate.a = a

	for ff in _fireflies:
		var sp: TextureRect = ff["node"]
		var ph := _anim_t * float(ff["speed"]) + float(ff["phase"])
		var base: Vector2 = ff["base"]
		sp.position = Vector2(
			base.x + sin(ph) * float(ff["amp_x"]),
			base.y + cos(ph * 0.85) * float(ff["amp_y"])
		)
		sp.modulate.a = 0.25 + (sin(ph * 2.1) * 0.5 + 0.5) * 0.7


func _on_new_game_pressed() -> void:
	AudioManager.play_sfx("quest_accept")
	SaveManager.pending_load_on_world_ready = false
	InventoryManager.reset_for_new_game()
	GameState.reset_for_new_game()
	QuestManager.reset_for_new_game()
	get_tree().change_scene_to_file(WORLD_SCENE_PATH)


func _on_continue_pressed() -> void:
	if not SaveManager.has_save_file():
		return
	AudioManager.play_sfx("interact")
	SaveManager.pending_load_on_world_ready = true
	get_tree().change_scene_to_file(WORLD_SCENE_PATH)


func _on_help_pressed() -> void:
	AudioManager.play_sfx("interact")
	help_box.visible = not help_box.visible


func _on_quit_pressed() -> void:
	get_tree().quit()
