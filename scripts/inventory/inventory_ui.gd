extends Control

signal closed

@onready var window_panel: PanelContainer = $CenterContainer/WindowPanel
@onready var stats_label: Label = $CenterContainer/WindowPanel/VBox/StatsSummary
@onready var items_list_box: VBoxContainer = $CenterContainer/WindowPanel/VBox/Scroll/ItemsVBox
@onready var feedback_label: Label = $CenterContainer/WindowPanel/VBox/FeedbackLabel
@onready var btn_close: Button = $CenterContainer/WindowPanel/VBox/Header/BtnClose


func _ready() -> void:
	visible = false
	window_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.08, 0.1, 0.15, 0.97), Color(0.88, 0.74, 0.38), 3, 18))
	UIThemeHelper.style_button(btn_close, Color(0.82, 0.45, 0.45))
	btn_close.pressed.connect(close_panel)
	InventoryManager.inventory_changed.connect(_refresh_if_visible)
	InventoryManager.equipment_changed.connect(_refresh_if_visible)
	GameState.stats_changed.connect(_refresh_if_visible)


func open_panel() -> void:
	visible = true
	feedback_label.text = "Pilih item untuk menggunakan ramuan atau memasang perlengkapan."
	_rebuild_list()


func close_panel() -> void:
	visible = false
	closed.emit()


func _refresh_if_visible() -> void:
	if visible:
		_rebuild_list()


func _rebuild_list() -> void:
	stats_label.text = "HP: %d/%d   |   ATK: %d   |   DEF: %d   |   SPEED: %d   |   GOLD: %d" % [
		GameState.hp, GameState.get_max_hp(),
		GameState.get_attack(), GameState.get_defense(),
		int(GameState.get_move_speed()), GameState.gold
	]

	for c in items_list_box.get_children():
		c.queue_free()

	var item_ids := InventoryManager.items.keys()
	if item_ids.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "Tas inventori masih kosong."
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		items_list_box.add_child(empty_lbl)
		return

	for raw_id in item_ids:
		var item_id := str(raw_id)
		var count := InventoryManager.get_item_count(item_id)
		var def := InventoryManager.get_item_def(item_id)
		var row_card := PanelContainer.new()
		var is_eq := InventoryManager.is_equipped(item_id)
		var border_c := Color(0.45, 0.9, 0.62) if is_eq else Color(0.35, 0.4, 0.54)
		row_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.13, 0.15, 0.22, 0.95), border_c, 1, 10))

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 12)
		row_card.add_child(hbox)

		var icon_rect := TextureRect.new()
		icon_rect.custom_minimum_size = Vector2(36, 36)
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		var icon_path := str(def.get("icon", ""))
		if icon_path != "" and ResourceLoader.exists(icon_path):
			icon_rect.texture = load(icon_path)
		hbox.add_child(icon_rect)

		var info_vbox := VBoxContainer.new()
		info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var title_lbl := Label.new()
		var badge := " [TERPASANG]" if is_eq else ""
		title_lbl.text = "%s  x%d%s" % [str(def.get("name", item_id)), count, badge]
		title_lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.72) if not is_eq else Color(0.55, 1.0, 0.7))
		title_lbl.add_theme_font_size_override("font_size", 15)
		info_vbox.add_child(title_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = str(def.get("description", ""))
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_color_override("font_color", Color(0.78, 0.82, 0.9))
		desc_lbl.add_theme_font_size_override("font_size", 12)
		info_vbox.add_child(desc_lbl)
		hbox.add_child(info_vbox)

		var itype := str(def.get("type", ""))
		if itype in ["consumable", "equipment"]:
			var action_btn := Button.new()
			action_btn.custom_minimum_size = Vector2(106, 36)
			if itype == "consumable":
				action_btn.text = "Gunakan"
				UIThemeHelper.style_button(action_btn, Color(0.45, 0.86, 0.56))
			else:
				action_btn.text = "Lepas" if is_eq else "Pasang"
				UIThemeHelper.style_button(action_btn, Color(0.52, 0.78, 0.96))
			action_btn.pressed.connect(func():
				feedback_label.text = InventoryManager.use_or_equip_item(item_id)
				_rebuild_list()
			)
			hbox.add_child(action_btn)
		else:
			var qtag := Label.new()
			qtag.text = "[Item Quest]"
			qtag.add_theme_color_override("font_color", Color(0.95, 0.82, 0.42))
			hbox.add_child(qtag)

		items_list_box.add_child(row_card)
