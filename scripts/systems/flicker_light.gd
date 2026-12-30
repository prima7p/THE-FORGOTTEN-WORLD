extends Node2D

@export var animate_frames: bool = false
@export var frame_interval: float = 0.18
@export var base_glow_alpha: float = 0.55

var timer: float = 0.0
var pulse_t: float = 0.0


func _ready() -> void:
	pulse_t = randf() * TAU


func _process(delta: float) -> void:
	pulse_t += delta * 4.5
	if animate_frames and has_node("Sprite2D"):
		timer += delta
		if timer >= frame_interval:
			timer = 0.0
			var sp: Sprite2D = $Sprite2D
			if sp.hframes > 1:
				sp.frame = (sp.frame + 1) % sp.hframes
	if has_node("PointLight2D"):
		var pl: PointLight2D = $PointLight2D
		var base_e: float = float(pl.get_meta("base_energy", 0.9))
		var mult: float = float(pl.get_meta("cycle_mult", 1.0))
		pl.energy = clampf((base_e + sin(pulse_t) * 0.12) * mult, 0.0, 2.2)
	if has_node("Glow"):
		var glow: Sprite2D = $Glow
		var wave := sin(pulse_t) * 0.08
		glow.modulate.a = clampf(base_glow_alpha + wave, 0.2, 0.9)
		var s := 1.0 + wave * 0.5
		glow.scale = Vector2(s, s)
