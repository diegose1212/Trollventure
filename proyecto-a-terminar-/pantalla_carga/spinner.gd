extends Control

@export var color_spinner: Color = Color(1, 1, 1)
@export var grosor: float = 6.0
@export var radio: float = 24.0
@export var velocidad: float = 1.0

func _ready():
	pivot_offset = size / 2
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "rotation_degrees", 360.0, velocidad).as_relative()

func _draw():
	var centro = size / 2
	draw_arc(centro, radio, 0.0, 4.7, 64, color_spinner, grosor, true)
