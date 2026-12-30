extends CanvasLayer

@onready var hud_stats_panel: PanelContainer = $HUDRoot/TopLeftPanel
@onready var hp_bar: ProgressBar = $HUDRoot/TopLeftPanel/VBox/HPRow/HPBar
@onready var hp_label: Label = $HUDRoot/TopLeftPanel/VBox/HPRow/HPBar/HPLabel
@onready var gold_label: Label = $HUDRoot/TopLeftPanel/VBox/MetaRow/GoldLabel
@onready var stats_badge: Label = $HUDRoot/TopLeftPanel/VBox/MetaRow/StatsBadge
@onready var area_label: Label = $HUDRoot/TopLeftPanel/VBox/AreaLabel
@onready var env_label: Label = $HUDRoot/TopLeftPanel/VBox/EnvLabel

@onready var quest_tracker_panel: PanelContainer = $HUDRoot/TopRightQuestTracker
@onready var tracker_list_label: Label = $HUDRoot/TopRightQuestTracker/VBox/TrackerBody

@onready var interact_hud_panel: PanelContainer = $HUDRoot/BottomInteractHint
@onready var interact_hud_label: Label = $HUDRoot/BottomInteractHint/InteractLabel

@onready var btn_inv: Button = $HUDRoot/QuickBar/BtnInventory
@onready var btn_quests: Button = $HUDRoot/QuickBar/BtnQuests
@onready var btn_save_quick: Button = $HUDRoot/QuickBar/BtnQuickSave
@onready var btn_pause: Button = $HUDRoot/QuickBar/BtnPause
@onready var btn_time: Button = $HUDRoot/QuickBar/BtnTime
@onready var btn_weather: Button = $HUDRoot/QuickBar/BtnWeather

@onready var toast_box: VBoxContainer = $HUDRoot/ToastContainer
@onready var fade_rect: ColorRect = $HUDRoot/TransitionFade

@onready var dialogue_panel: Control = $DialoguePanel
@onready var inventory_panel: Control = $InventoryPanel
@onready var quest_panel: Control = $QuestPanel
@onready var shop_panel: Control = $ShopPanel
@onready var pause_panel: Control = $PausePanel


func _ready() -> void:
	add_to_group("ui_root")
	_style_hud()

	GameState.stats_changed.connect(_refresh_hud)
	GameState.gold_changed.connect(func(_g): _refresh_hud())
	GameState.location_changed.connect(func(_loc): _refresh_hud())
	GameState.notification_requested.connect(_spawn_toast)
	QuestManager.quests_updated.connect(_refresh_quest_tracker)

	btn_inv.pressed.connect(toggle_inventory)
	btn_quests.pressed.connect(toggle_quest_list)
	btn_save_quick.pressed.connect(func():
		AudioManager.play_sfx("interact")
		SaveManager.save_game()
	)
	btn_pause.pressed.connect(toggle_pause_menu)
	btn_time.pressed.connect(_on_time_btn_pressed)
	btn_weather.pressed.connect(_on_weather_btn_pressed)

	dialogue_panel.closed.connect(_sync_blocking_state)
	dialogue_panel.shop_requested.connect(func(sid: String, stitle: String):
		open_shop_interface(sid, stitle)
	)
	dialogue_panel.quest_log_requested.connect(func():
		toggle_quest_list()
	)
	inventory_panel.closed.connect(_sync_blocking_state)
	quest_panel.closed.connect(_sync_blocking_state)
	shop_panel.closed.connect(_sync_blocking_state)
	pause_panel.closed.connect(_sync_blocking_state)

	_connect_player_signals.call_deferred()
	_refresh_hud()
	_refresh_quest_tracker()


func _style_hud() -> void:
	hud_stats_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.28, 0.19, 0.12, 0.94), Color(0.82, 0.62, 0.34), 2, 10))
	quest_tracker_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.26, 0.18, 0.11, 0.92), Color(0.76, 0.56, 0.30), 2, 10))
	interact_hud_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.32, 0.21, 0.13, 0.95), Color(0.95, 0.8, 0.42), 2, 8))

	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.2, 0.08, 0.1, 0.95)
	bar_bg.set_border_width_all(1)
	bar_bg.border_color = Color(0.45, 0.25, 0.28)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color(0.86, 0.24, 0.32, 1.0)
	hp_bar.add_theme_stylebox_override("background", bar_bg)
	hp_bar.add_theme_stylebox_override("fill", bar_fill)

	UIThemeHelper.style_button(btn_inv, Color(0.52, 0.78, 0.96))
	UIThemeHelper.style_button(btn_quests, Color(0.92, 0.78, 0.38))
	UIThemeHelper.style_button(btn_save_quick, Color(0.48, 0.86, 0.62))
	UIThemeHelper.style_button(btn_pause, Color(0.75, 0.72, 0.82))
	UIThemeHelper.style_button(btn_time, Color(0.95, 0.78, 0.36))
	UIThemeHelper.style_button(btn_weather, Color(0.48, 0.82, 0.96))


func _on_time_btn_pressed() -> void:
	var wc := get_tree().get_first_node_in_group("world_controller")
	if wc != null and wc.has_method("cycle_time_preset"):
		wc.call("cycle_time_preset")


func _on_weather_btn_pressed() -> void:
	var wc := get_tree().get_first_node_in_group("world_controller")
	if wc != null and wc.has_method("cycle_weather"):
		wc.call("cycle_weather")


func _on_env_status_changed(time_str: String, weather_str: String) -> void:
	if env_label != null:
		env_label.text = "%s  •  Cuaca: %s" % [time_str, weather_str]


func _connect_player_signals() -> void:
	var pl := get_tree().get_first_node_in_group("player")
	if pl != null and pl.has_signal("interactable_changed"):
		pl.connect("interactable_changed", _on_player_interactable_changed)
	var wc := get_tree().get_first_node_in_group("world_controller")
	if wc != null and wc.has_signal("environment_status_changed"):
		wc.connect("environment_status_changed", _on_env_status_changed)
		if wc.has_method("get_time_label") and wc.has_method("get_weather_label"):
			_on_env_status_changed(str(wc.call("get_time_label")), str(wc.call("get_weather_label")))


func _on_player_interactable_changed(prompt_str: String) -> void:
	if prompt_str != "" and not GameState.ui_blocking_input:
		interact_hud_label.text = prompt_str
		interact_hud_panel.visible = true
	else:
		interact_hud_panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		if not dialogue_panel.visible and not shop_panel.visible and not pause_panel.visible:
			get_viewport().set_input_as_handled()
			toggle_inventory()
	elif event.is_action_pressed("toggle_quests"):
		if not dialogue_panel.visible and not shop_panel.visible and not pause_panel.visible:
			get_viewport().set_input_as_handled()
			toggle_quest_list()
	elif event.is_action_pressed("pause_menu"):
		get_viewport().set_input_as_handled()
		if dialogue_panel.visible:
			dialogue_panel.call("close_dialogue")
		elif shop_panel.visible:
			shop_panel.call("close_shop")
		elif inventory_panel.visible:
			inventory_panel.call("close_panel")
		elif quest_panel.visible:
			quest_panel.call("close_panel")
		else:
			toggle_pause_menu()


func toggle_inventory() -> void:
	AudioManager.play_sfx("interact")
	if inventory_panel.visible:
		inventory_panel.call("close_panel")
	else:
		quest_panel.visible = false
		inventory_panel.call("open_panel")
	_sync_blocking_state()


func toggle_quest_list() -> void:
	AudioManager.play_sfx("interact")
	if quest_panel.visible:
		quest_panel.call("close_panel")
	else:
		inventory_panel.visible = false
		quest_panel.call("open_panel")
	_sync_blocking_state()


func toggle_pause_menu() -> void:
	AudioManager.play_sfx("interact")
	if pause_panel.visible:
		pause_panel.call("close_pause")
	else:
		pause_panel.call("open_pause")
	_sync_blocking_state()


func open_npc_dialogue(npc: Node) -> void:
	inventory_panel.visible = false
	quest_panel.visible = false
	shop_panel.visible = false
	pause_panel.visible = false
	dialogue_panel.call("open_for_npc", npc)
	_sync_blocking_state()


func open_quest_board_dialogue() -> void:
	inventory_panel.visible = false
	quest_panel.visible = false
	shop_panel.visible = false
	pause_panel.visible = false
	dialogue_panel.call("open_quest_board")
	_sync_blocking_state()


func open_simple_message(title: String, body: String) -> void:
	inventory_panel.visible = false
	quest_panel.visible = false
	shop_panel.visible = false
	pause_panel.visible = false
	dialogue_panel.call("open_message", title, body)
	_sync_blocking_state()


func open_shop_interface(shop_id: String, shop_title: String) -> void:
	dialogue_panel.visible = false
	inventory_panel.visible = false
	quest_panel.visible = false
	pause_panel.visible = false
	shop_panel.call("open_shop", shop_id, shop_title)
	_sync_blocking_state()


func _sync_blocking_state() -> void:
	GameState.ui_blocking_input = (
		dialogue_panel.visible
		or inventory_panel.visible
		or quest_panel.visible
		or shop_panel.visible
		or pause_panel.visible
	)
	if GameState.ui_blocking_input:
		interact_hud_panel.visible = false


func _refresh_hud() -> void:
	var max_h := GameState.get_max_hp()
	hp_bar.max_value = max_h
	hp_bar.value = GameState.hp
	hp_label.text = "HP %d / %d" % [GameState.hp, max_h]
	gold_label.text = "%d Gold" % GameState.gold
	stats_badge.text = "ATK %d  |  DEF %d" % [GameState.get_attack(), GameState.get_defense()]
	area_label.text = GameState.current_area


func _refresh_quest_tracker() -> void:
	var active_q := QuestManager.get_active_quests()
	if active_q.is_empty():
		var avail_q := QuestManager.get_available_board_quests()
		if avail_q.is_empty():
			tracker_list_label.text = "Semua 5 misi Ancient Village selesai!\nSelamat, pahlawan Mystic Island!"
		else:
			tracker_list_label.text = "Belum ada misi aktif.\nBicara dengan Elder Aldric (!) atau\nperiksa Papan Quest di alun-alun."
		return

	var lines: PackedStringArray = []
	for q in active_q:
		var qid := str(q["id"])
		var prog := QuestManager.get_progress(qid)
		var title := str(q.get("title", qid))
		if bool(prog.get("ready_to_turn_in", false)):
			lines.append("★ %s\n   -> %s" % [title, str(q.get("turn_in_text", "Lapor selesai"))])
		else:
			lines.append("• %s (%d/%d)\n   %s" % [
				title,
				int(prog.get("current", 0)),
				int(prog.get("required", 1)),
				str(q.get("objective_text", ""))
			])
	tracker_list_label.text = "\n".join(lines)


func _spawn_toast(message: String, color: Color) -> void:
	while toast_box.get_child_count() >= 3:
		toast_box.get_child(0).queue_free()
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.2, 0.14, 0.09, 0.94), color, 1, 7))
	var lbl := Label.new()
	lbl.text = message
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_font_size_override("font_size", 12)
	card.add_child(lbl)
	toast_box.add_child(card)

	var tw := create_tween()
	tw.tween_interval(2.8)
	tw.tween_property(card, "modulate:a", 0.0, 0.5)
	tw.tween_callback(card.queue_free)


func play_transition_flash() -> void:
	fade_rect.modulate.a = 0.85
	fade_rect.visible = true
	var tw := create_tween()
	tw.tween_property(fade_rect, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func(): fade_rect.visible = false)
