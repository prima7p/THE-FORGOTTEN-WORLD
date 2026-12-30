extends Control

signal closed

@onready var window_panel: PanelContainer = $CenterContainer/WindowPanel
@onready var quests_vbox: VBoxContainer = $CenterContainer/WindowPanel/VBox/Scroll/QuestsVBox
@onready var summary_label: Label = $CenterContainer/WindowPanel/VBox/SummaryLabel
@onready var btn_close: Button = $CenterContainer/WindowPanel/VBox/Header/BtnClose


func _ready() -> void:
	visible = false
	window_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.08, 0.1, 0.15, 0.97), Color(0.88, 0.74, 0.38), 3, 18))
	UIThemeHelper.style_button(btn_close, Color(0.82, 0.45, 0.45))
	btn_close.pressed.connect(close_panel)
	QuestManager.quests_updated.connect(_refresh_if_visible)


func open_panel() -> void:
	visible = true
	_rebuild_quests()


func close_panel() -> void:
	visible = false
	closed.emit()


func _refresh_if_visible() -> void:
	if visible:
		_rebuild_quests()


func _rebuild_quests() -> void:
	for c in quests_vbox.get_children():
		c.queue_free()

	var all_q := QuestManager.get_all_quests()
	var completed_cnt := 0
	var active_cnt := 0

	for q in all_q:
		var qid := str(q["id"])
		var st := QuestManager.get_status(qid)
		if st == "completed":
			completed_cnt += 1
		elif st == "active":
			active_cnt += 1

		var border_c := Color(0.36, 0.4, 0.5)
		var status_badge := "[TERKUNCI]"
		var badge_color := Color(0.6, 0.6, 0.66)
		match st:
			"completed":
				border_c = Color(0.38, 0.85, 0.54)
				status_badge = "[SELESAI]"
				badge_color = Color(0.45, 0.98, 0.62)
			"active":
				border_c = Color(0.94, 0.78, 0.35)
				status_badge = "[AKTIF]"
				badge_color = Color(1.0, 0.88, 0.42)
			"available":
				border_c = Color(0.44, 0.72, 0.94)
				status_badge = "[TERSEDIA]"
				badge_color = Color(0.55, 0.84, 1.0)

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.12, 0.14, 0.21, 0.95), border_c, 2, 12))
		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 5)
		card.add_child(vbox)

		var top_row := HBoxContainer.new()
		var title_lbl := Label.new()
		title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_lbl.text = "%d. %s" % [int(q.get("order", 1)), str(q.get("title", qid))]
		title_lbl.add_theme_font_size_override("font_size", 16)
		title_lbl.add_theme_color_override("font_color", Color(0.98, 0.95, 0.86))
		top_row.add_child(title_lbl)

		var st_lbl := Label.new()
		st_lbl.text = status_badge
		st_lbl.add_theme_color_override("font_color", badge_color)
		st_lbl.add_theme_font_size_override("font_size", 14)
		top_row.add_child(st_lbl)
		vbox.add_child(top_row)

		var desc_lbl := Label.new()
		desc_lbl.text = str(q.get("description", ""))
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_color_override("font_color", Color(0.78, 0.82, 0.9))
		desc_lbl.add_theme_font_size_override("font_size", 12)
		vbox.add_child(desc_lbl)

		var prog := QuestManager.get_progress(qid)
		var bottom_row := HBoxContainer.new()
		var obj_lbl := Label.new()
		obj_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if st == "completed":
			obj_lbl.text = "Tujuan selesai! Hadiah diterima (%d Gold)." % int(q.get("reward_gold", 0))
			obj_lbl.add_theme_color_override("font_color", Color(0.55, 0.95, 0.68))
		elif st == "active":
			if bool(prog.get("ready_to_turn_in", false)):
				obj_lbl.text = "Siap Lapor: %s" % str(q.get("turn_in_text", ""))
				obj_lbl.add_theme_color_override("font_color", Color(0.48, 1.0, 0.64))
			else:
				obj_lbl.text = "Progres: %s (%d / %d)  |  Hadiah: %d Gold" % [
					str(q.get("objective_text", "")),
					int(prog.get("current", 0)),
					int(prog.get("required", 1)),
					int(q.get("reward_gold", 0))
				]
				obj_lbl.add_theme_color_override("font_color", Color(0.98, 0.88, 0.55))
		elif st == "available":
			obj_lbl.text = "Hadiah: %d Gold  —  Bicara dengan pemberi misi atau ambil sekarang" % int(q.get("reward_gold", 0))
			obj_lbl.add_theme_color_override("font_color", Color(0.65, 0.84, 0.98))
		else:
			obj_lbl.text = "Selesaikan misi Explore the Ancient Forest terlebih dahulu."
			obj_lbl.add_theme_color_override("font_color", Color(0.55, 0.56, 0.62))
		obj_lbl.add_theme_font_size_override("font_size", 12)
		bottom_row.add_child(obj_lbl)

		if st == "available":
			var btn_accept := Button.new()
			btn_accept.text = "Terima Misi"
			UIThemeHelper.style_button(btn_accept, Color(0.94, 0.78, 0.36))
			btn_accept.pressed.connect(func():
				QuestManager.accept_quest(qid)
				_rebuild_quests()
			)
			bottom_row.add_child(btn_accept)

		vbox.add_child(bottom_row)
		quests_vbox.add_child(card)

	summary_label.text = "Misi Selesai: %d / %d   |   Misi Aktif: %d" % [completed_cnt, all_q.size(), active_cnt]
