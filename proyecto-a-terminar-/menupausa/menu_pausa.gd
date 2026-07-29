extends CanvasLayer

signal reanudar
signal reiniciar
signal salir

@onready var boton_reanudar = $PanelPausa/BotonReanudar
@onready var boton_reiniciar = $PanelPausa/BotonReiniciar
@onready var boton_salir = $PanelPausa/BotonSalir
func _ready():
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	boton_reanudar.pressed.connect(_on_reanudar_pressed)
	boton_reiniciar.pressed.connect(_on_reiniciar_pressed)
	boton_salir.pressed.connect(_on_salir_pressed)

func mostrar():
	visible = true
	get_tree().paused = true

func ocultar():
	visible = false
	get_tree().paused = false

func _on_reanudar_pressed():
	ocultar()
	reanudar.emit()

func _on_reiniciar_pressed():
	ocultar()
	reiniciar.emit()

func _on_salir_pressed():
	ocultar()
	salir.emit()
