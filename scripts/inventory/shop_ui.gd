extends Control

signal closed

@onready var window_panel: PanelContainer = $CenterContainer/WindowPanel
@onready var title_label: Label = $CenterContainer/WindowPanel/VBox/Header/TitleLabel
@onready var gold_label: Label = $CenterContainer/WindowPanel/VBox/Header/GoldLabel
@onready var items_vbox: VBoxContainer = $CenterContainer/WindowPanel/VBox/Scroll/ShopItemsVBox
@onready var feedback_label: Label = $CenterContainer/WindowPanel/VBox/FeedbackLabel
@onready var btn_close: Button = $CenterContainer/WindowPanel/VBox/Header/BtnClose

var current_shop_id: String = "merchant"


func _ready() -> void:
	visible = false
	window_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.08, 0.1, 0.15, 0.97), Color(0.9, 0.76, 0.38), 3, 18))
	UIThemeHelper.style_button(btn_close, Color(0.82, 0.45, 0.45))
	btn_close.pressed.connect(close_shop)
	GameState.gold_changed.connect(func(_g):
		if visible:
			_rebuild_shop()
	)


func open_shop(shop_id: String, shop_title: String) -> void:
	current_shop_id = shop_id
	title_label.text = "TOKO: " + shop_title
	feedback_label.text = "Pilih perlengkapan atau bekal petualangan yang ingin kamu beli."
	visible = true
	_rebuild_shop()


func close_shop() -> void:
	visible = false
	closed.emit()


func _rebuild_shop() -> void:
	gold_label.text = "Gold Kamu: %d G" % GameState.gold
	for c in items_vbox.get_children():
		c.queue_free()

	var catalog := InventoryManager.get_shop_items(current_shop_id)
	for def in catalog:
		var item_id := str(def.get("id", ""))
		var price := int(def.get("price", 0))
		var owned := InventoryManager.get_item_count(item_id)

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.13, 0.15, 0.22, 0.95), Color(0.42, 0.48, 0.62), 1, 10))
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 12)
		card.add_child(hbox)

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
		var name_lbl := Label.new()
		name_lbl.text = "%s   (Dimiliki: %d)" % [str(def.get("name", item_id)), owned]
		name_lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.75))
		name_lbl.add_theme_font_size_override("font_size", 15)
		info_vbox.add_child(name_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = str(def.get("description", ""))
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_color_override("font_color", Color(0.78, 0.82, 0.9))
		desc_lbl.add_theme_font_size_override("font_size", 12)
		info_vbox.add_child(desc_lbl)
		hbox.add_child(info_vbox)

		var buy_btn := Button.new()
		buy_btn.custom_minimum_size = Vector2(130, 38)
		buy_btn.text = "Beli (%d G)" % price
		buy_btn.disabled = (GameState.gold < price)
		UIThemeHelper.style_button(buy_btn, Color(0.92, 0.76, 0.34))
		buy_btn.pressed.connect(func():
			var res := InventoryManager.buy_item(item_id)
			feedback_label.text = str(res.get("message", ""))
			_rebuild_shop()
		)
		hbox.add_child(buy_btn)
		items_vbox.add_child(card)
