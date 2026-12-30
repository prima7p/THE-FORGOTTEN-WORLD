extends Control

signal closed

const MAIN_MENU_PATH := "res://scenes/ui/MainMenu.tscn"

@onready var window_panel: PanelContainer = $CenterContainer/WindowPanel
@onready var btn_resume: Button = $CenterContainer/WindowPanel/VBox/BtnResume
@onready var btn_save: Button = $CenterContainer/WindowPanel/VBox/BtnSave
@onready var btn_load: Button = $CenterContainer/WindowPanel/VBox/BtnLoad
@onready var btn_main_menu: Button = $CenterContainer/WindowPanel/VBox/BtnMainMenu
@onready var status_label: Label = $CenterContainer/WindowPanel/VBox/StatusLabel


func _ready() -> void:
	visible = false
	window_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.08, 0.1, 0.16, 0.97), Color(0.88, 0.74, 0.38), 3, 20))
	UIThemeHelper.style_button(btn_resume, Color(0.45, 0.85, 0.58))
	UIThemeHelper.style_button(btn_save, Color(0.48, 0.78, 0.96))
	UIThemeHelper.style_button(btn_load, Color(0.9, 0.76, 0.38))
	UIThemeHelper.style_button(btn_main_menu, Color(0.84, 0.45, 0.45))

	btn_resume.pressed.connect(close_pause)
	btn_save.pressed.connect(_on_save_pressed)
	btn_load.pressed.connect(_on_load_pressed)
	btn_main_menu.pressed.connect(_on_main_menu_pressed)


func open_pause() -> void:
	visible = true
	btn_load.disabled = not SaveManager.has_save_file()
	status_label.text = "Permainan dijeda. Kamu dapat menyimpan progress ke JSON kapan saja."
	btn_resume.grab_focus()


func close_pause() -> void:
	visible = false
	closed.emit()


func _on_save_pressed() -> void:
	AudioManager.play_sfx("interact")
	if SaveManager.save_game():
		status_label.text = "Progress tersimpan ke user://ancient_village_save.json!"
		btn_load.disabled = false


func _on_load_pressed() -> void:
	if not SaveManager.has_save_file():
		return
	AudioManager.play_sfx("interact")
	SaveManager.load_game(true)
	status_label.text = "Progress berhasil dimuat!"
	close_pause()


func _on_main_menu_pressed() -> void:
	AudioManager.play_sfx("interact")
	GameState.ui_blocking_input = false
	get_tree().change_scene_to_file(MAIN_MENU_PATH)
