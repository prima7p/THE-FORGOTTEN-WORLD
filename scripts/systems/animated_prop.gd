extends Node2D

@export var sheet_texture: Texture2D
@export var frame_count: int = 3
@export var fps: float = 6.0


func _ready() -> void:
	if not has_node("AnimatedSprite2D") or sheet_texture == null:
		return
	var anim_sp: AnimatedSprite2D = $AnimatedSprite2D
	var sf := SpriteFrames.new()
	if not sf.has_animation("default"):
		sf.add_animation("default")
	sf.set_animation_loop("default", true)
	sf.set_animation_speed("default", fps)

	var fw := int(sheet_texture.get_width() / maxi(1, frame_count))
	var fh := sheet_texture.get_height()
	for i in range(frame_count):
		var at := AtlasTexture.new()
		at.atlas = sheet_texture
		at.region = Rect2(i * fw, 0, fw, fh)
		sf.add_frame("default", at)

	anim_sp.sprite_frames = sf
	anim_sp.play("default")
