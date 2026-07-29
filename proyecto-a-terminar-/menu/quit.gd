extends TextureButton


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(quit)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func quit():
	get_tree().quit()
