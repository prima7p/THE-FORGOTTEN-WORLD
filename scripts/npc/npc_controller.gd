extends StaticBody2D

@export var npc_id: String = "villager_1"
@export var display_name: String = "Villager"
@export var role_title: String = "Penduduk Desa"
@export var sprite_texture: Texture2D
@export var portrait_texture: Texture2D
@export var greeting_lines: PackedStringArray = [
	"Selamat datang di Ancient Village, pengembara!"
]
@export var shop_id: String = ""
@export var is_innkeeper: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var quest_marker: Sprite2D = $QuestMarker
@onready var name_tag: Label = $NameTag
@onready var interact_area: Area2D = $InteractArea

var idle_timer: float = 0.0
var bob_time: float = 0.0
var marker_base_y: float = -24.0
var tex_excl: Texture2D = preload("res://assets/sprites/ui_quest_excl.png")
var tex_check: Texture2D = preload("res://assets/sprites/ui_quest_check.png")


func _ready() -> void:
	add_to_group("npcs")
	if sprite_texture != null and sprite != null:
		sprite.texture = sprite_texture
	if sprite != null and sprite.texture != null:
		var fh := float(sprite.texture.get_height()) / float(maxi(1, sprite.vframes))
		sprite.position.y = -roundf(fh * 0.5) + 1.0
		marker_base_y = -fh - 6.0
	if name_tag != null:
		name_tag.text = display_name
	if interact_area != null:
		interact_area.add_to_group("interactable")
		interact_area.set_meta("owner_npc", self)
	bob_time = randf() * TAU
	QuestManager.quests_updated.connect(_refresh_quest_marker)
	_refresh_quest_marker()


func _process(delta: float) -> void:
	idle_timer += delta
	bob_time += delta * 3.5
	if idle_timer >= 0.55:
		idle_timer = 0.0
		if sprite != null and sprite.hframes > 1:
			sprite.frame = (sprite.frame + 1) % sprite.hframes
	if quest_marker != null and quest_marker.visible:
		quest_marker.position.y = marker_base_y + sin(bob_time) * 2.0


func _refresh_quest_marker() -> void:
	if quest_marker == null:
		return
	var state := QuestManager.get_npc_marker_state(npc_id)
	if state == "turn_in":
		quest_marker.texture = tex_check
		quest_marker.visible = true
	elif state == "offer":
		quest_marker.texture = tex_excl
		quest_marker.visible = true
	else:
		quest_marker.visible = false


func get_interaction_prompt() -> String:
	return "[E] Bicara: %s" % display_name


func interact(_player: Node) -> void:
	AudioManager.play_sfx("interact")
	GameState.register_welcome_contact(npc_id)
	var ui_root := get_tree().get_first_node_in_group("ui_root")
	if ui_root != null and ui_root.has_method("open_npc_dialogue"):
		ui_root.call("open_npc_dialogue", self)
