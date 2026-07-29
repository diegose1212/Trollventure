extends Button


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(play)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func play():
	get_tree().change_scene_to_file("res://Proyecto juego mapa.tscn")
