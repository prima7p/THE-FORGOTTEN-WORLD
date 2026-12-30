extends Control

signal closed
signal shop_requested(shop_id: String, shop_title: String)
signal quest_log_requested

@onready var box_panel: PanelContainer = $DialogueBox
@onready var portrait_rect: TextureRect = $DialogueBox/HBox/PortraitFrame/Portrait
@onready var portrait_frame: PanelContainer = $DialogueBox/HBox/PortraitFrame
@onready var name_label: Label = $DialogueBox/HBox/ContentVBox/HeaderHBox/NameLabel
@onready var role_label: Label = $DialogueBox/HBox/ContentVBox/HeaderHBox/RoleLabel
@onready var text_label: RichTextLabel = $DialogueBox/HBox/ContentVBox/DialogueText
@onready var choices_box: VBoxContainer = $DialogueBox/HBox/ContentVBox/ChoicesBox

var active_npc: Node = null
var lines_queue: Array[String] = []
var line_index: int = 0
var reveal_progress: float = 0.0
var is_revealing: bool = false
var input_cooldown: float = 0.0


func _ready() -> void:
	visible = false
	box_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.07, 0.09, 0.14, 0.97), Color(0.9, 0.76, 0.38), 3, 16))
	portrait_frame.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.13, 0.15, 0.22, 1.0), Color(0.75, 0.62, 0.34), 2, 4))


func _process(delta: float) -> void:
	if not visible:
		return
	if input_cooldown > 0.0:
		input_cooldown -= delta
	if is_revealing:
		reveal_progress += delta * 65.0
		var total_chars := text_label.get_total_character_count()
		text_label.visible_characters = int(reveal_progress)
		if text_label.visible_characters >= total_chars:
			text_label.visible_characters = -1
			is_revealing = false


func _unhandled_input(event: InputEvent) -> void:
	if not visible or input_cooldown > 0.0:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		if is_revealing:
			text_label.visible_characters = -1
			is_revealing = false
		elif line_index + 1 < lines_queue.size():
			line_index += 1
			_show_current_line()
		elif choices_box.get_child_count() == 1:
			var btn := choices_box.get_child(0)
			if btn is Button:
				(btn as Button).pressed.emit()


func open_for_npc(npc: Node) -> void:
	active_npc = npc
	visible = true
	input_cooldown = 0.16
	portrait_frame.visible = (npc.portrait_texture != null)
	if npc.portrait_texture != null:
		portrait_rect.texture = npc.portrait_texture
	name_label.text = str(npc.display_name)
	role_label.text = "— " + str(npc.role_title)

	lines_queue.clear()
	for l in npc.greeting_lines:
		lines_queue.append(str(l))

	# Add contextual quest hint line
	var turn_ins := QuestManager.get_quests_for_npc_turn_in(str(npc.npc_id))
	var offers := QuestManager.get_quests_for_npc_offer(str(npc.npc_id))
	if not turn_ins.is_empty():
		lines_queue = ["Luar biasa! Kamu berhasil menyelesaikan tugas: \"%s\"!" % str(turn_ins[0].get("title", ""))]
	elif not offers.is_empty():
		var q0 := offers[0]
		lines_queue.append("\n[Misi Tersedia] %s: %s" % [str(q0.get("title", "")), str(q0.get("description", ""))])

	line_index = 0
	_rebuild_npc_choices()
	_show_current_line()


func open_quest_board() -> void:
	active_npc = null
	visible = true
	input_cooldown = 0.16
	portrait_frame.visible = false
	name_label.text = "Papan Pengumuman Quest"
	role_label.text = "— Alun-Alun Ancient Village"
	var avail := QuestManager.get_available_board_quests()
	var active_q := QuestManager.get_active_quests()
	var summary := "Daftar pengumuman resmi dari Tetua Desa dan warga Ancient Village."
	if avail.is_empty() and active_q.is_empty():
		summary += "\nSeluruh misi di Ancient Village telah berhasil diselesaikan! Desa kini damai dan sejahtera."
	elif avail.is_empty():
		summary += "\nSemua misi yang tertempel sudah kamu ambil (%d misi sedang aktif)." % active_q.size()
	else:
		summary += "\nTerdapat %d misi tersedia yang dapat kamu terima sekarang:" % avail.size()
	lines_queue = [summary]
	line_index = 0
	_clear_choices()

	for q in avail:
		var qid := str(q["id"])
		var title := str(q["title"])
		_add_choice_button("[Terima Misi] " + title, Color(0.95, 0.8, 0.36), func():
			QuestManager.accept_quest(qid)
			open_quest_board()
		)

	_add_choice_button("[Daftar Quest Lengkap (Q)]", Color(0.48, 0.78, 0.95), func():
		close_dialogue()
		quest_log_requested.emit()
	)
	_add_choice_button("[Tutup]", Color(0.65, 0.65, 0.72), func(): close_dialogue())
	_show_current_line()


func open_message(title: String, body: String) -> void:
	active_npc = null
	visible = true
	input_cooldown = 0.16
	portrait_frame.visible = false
	name_label.text = title
	role_label.text = ""
	lines_queue = [body]
	line_index = 0
	_clear_choices()
	_add_choice_button("[Tutup (E)]", Color(0.86, 0.72, 0.36), func(): close_dialogue())
	_show_current_line()


func _show_current_line() -> void:
	var txt := lines_queue[line_index] if line_index < lines_queue.size() else ""
	text_label.text = txt
	text_label.visible_characters = 0
	reveal_progress = 0.0
	is_revealing = true


func _rebuild_npc_choices() -> void:
	_clear_choices()
	if active_npc == null:
		return
	var nid := str(active_npc.npc_id)

	# 1. Turn-in ready quests
	for q in QuestManager.get_quests_for_npc_turn_in(nid):
		var qid := str(q["id"])
		var qtitle := str(q["title"])
		_add_choice_button("[Selesaikan Misi] " + qtitle, Color(0.42, 0.92, 0.58), func():
			QuestManager.complete_quest(qid)
			open_for_npc(active_npc)
		)

	# 2. Offer available quests (show highest priority first or all for this NPC)
	var offers := QuestManager.get_quests_for_npc_offer(nid)
	for i in range(mini(2, offers.size())):
		var q := offers[i]
		var qid := str(q["id"])
		var qtitle := str(q["title"])
		_add_choice_button("[Terima Misi] " + qtitle, Color(0.96, 0.8, 0.34), func():
			QuestManager.accept_quest(qid)
			open_for_npc(active_npc)
		)

	# 3. Shop button
	if str(active_npc.shop_id) != "":
		var sid := str(active_npc.shop_id)
		var stitle := "%s (%s)" % [str(active_npc.display_name), str(active_npc.role_title)]
		_add_choice_button("[Buka Toko] Beli Perlengkapan & Item", Color(0.46, 0.8, 0.98), func():
			close_dialogue()
			shop_requested.emit(sid, stitle)
		)

	# 4. Innkeeper rest & save
	if bool(active_npc.is_innkeeper):
		_add_choice_button("[Istirahat & Simpan] Pulihkan HP Penuh (Gratis)", Color(0.55, 0.9, 0.68), func():
			GameState.full_heal()
			AudioManager.play_sfx("heal")
			SaveManager.save_game()
			lines_queue = ["Selamat beristirahat! Tenagamu telah pulih sepenuhnya (%d/%d HP) dan progress perjalananmu telah disimpan." % [GameState.hp, GameState.get_max_hp()]]
			line_index = 0
			_show_current_line()
		)

	if line_index + 1 < lines_queue.size():
		_add_choice_button("[Lanjut Bicara]", Color(0.75, 0.78, 0.88), func():
			if line_index + 1 < lines_queue.size():
				line_index += 1
				_rebuild_npc_choices()
				_show_current_line()
		)

	_add_choice_button("[Selesai] Sampai jumpa", Color(0.68, 0.66, 0.72), func(): close_dialogue())


func _clear_choices() -> void:
	for c in choices_box.get_children():
		c.queue_free()


func _add_choice_button(caption: String, accent: Color, callback: Callable) -> void:
	var btn := Button.new()
	btn.text = caption
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_font_size_override("font_size", 14)
	UIThemeHelper.style_button(btn, accent)
	btn.pressed.connect(callback)
	choices_box.add_child(btn)
	if choices_box.get_child_count() == 1:
		btn.call_deferred("grab_focus")


func close_dialogue() -> void:
	visible = false
	active_npc = null
	closed.emit()
