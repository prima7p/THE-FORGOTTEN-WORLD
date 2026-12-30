extends Node

var bgm_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var sfx_cache: Dictionary = {}
var bgm_enabled: bool = true

const SFX_PATHS := {
	"interact": "res://assets/audio/sfx_interact.wav",
	"pickup": "res://assets/audio/sfx_pickup.wav",
	"quest_accept": "res://assets/audio/sfx_quest_accept.wav",
	"quest_complete": "res://assets/audio/sfx_quest_complete.wav",
	"buy": "res://assets/audio/sfx_buy.wav",
	"door": "res://assets/audio/sfx_door.wav",
	"heal": "res://assets/audio/sfx_heal.wav",
	"step": "res://assets/audio/sfx_step.wav"
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	bgm_player = AudioStreamPlayer.new()
	bgm_player.volume_db = -9.0
	add_child(bgm_player)
	bgm_player.finished.connect(_on_bgm_finished)

	for i in range(6):
		var sp := AudioStreamPlayer.new()
		sp.volume_db = -5.0
		add_child(sp)
		sfx_players.append(sp)

	for key in SFX_PATHS.keys():
		var path: String = SFX_PATHS[key]
		if ResourceLoader.exists(path):
			sfx_cache[key] = load(path)


func _is_dummy_audio() -> bool:
	return DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy"


func play_bgm(path: String = "res://assets/audio/village_bgm.wav") -> void:
	if not bgm_enabled or _is_dummy_audio():
		return
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStream = load(path)
	if bgm_player.stream == stream and bgm_player.playing:
		return
	bgm_player.stream = stream
	bgm_player.play()


func stop_bgm() -> void:
	if bgm_player:
		bgm_player.stop()


func _exit_tree() -> void:
	if bgm_player:
		bgm_player.stop()
		bgm_player.stream = null
	for sp in sfx_players:
		sp.stop()
		sp.stream = null
	sfx_cache.clear()


func _on_bgm_finished() -> void:
	if bgm_enabled and bgm_player.stream != null:
		bgm_player.play()


func play_sfx(sfx_name: String, pitch_variance: float = 0.05) -> void:
	if _is_dummy_audio() or not sfx_cache.has(sfx_name):
		return
	for sp in sfx_players:
		if not sp.playing:
			sp.stream = sfx_cache[sfx_name]
			sp.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
			sp.play()
			return
	var fallback := sfx_players[0]
	fallback.stream = sfx_cache[sfx_name]
	fallback.pitch_scale = 1.0
	fallback.play()
