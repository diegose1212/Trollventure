extends TextureButton  # o Button

@export var numero_nivel: int = 1
@export var ruta_nivel: String = ""

@onready var icono_candado: TextureRect = $IconoCandado  # si tienen uno

func _ready() -> void:
	pressed.connect(jugar)
	_actualizar_estado()

func _actualizar_estado():
	var desbloqueado = numero_nivel <= Controladorglobal.nivel_alcanzado
	disabled = not desbloqueado
	modulate = Color(1, 1, 1, 1) if desbloqueado else Color(0.5, 0.5, 0.5, 1)
	if icono_candado:
		icono_candado.visible = not desbloqueado

func jugar():
	if disabled:
		return
	ControladorCarga.ir_a_escena(ruta_nivel)
