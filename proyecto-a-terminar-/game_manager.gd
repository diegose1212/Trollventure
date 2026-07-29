extends Node

var checkpoint_position: Vector2 = Vector2.ZERO
var checkpoint_set: bool = false

func set_checkpoint(pos: Vector2) -> void:
	checkpoint_position = pos
	checkpoint_set = true

func get_respawn_position(posicion_inicial: Vector2) -> Vector2:
	if checkpoint_set:
		return checkpoint_position
	return posicion_inicial
