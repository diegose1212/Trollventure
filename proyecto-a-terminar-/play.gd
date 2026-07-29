extends TextureButton
@export var menu = PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(play)

func play():
	get_tree().change_scene_to_packed(menu)
