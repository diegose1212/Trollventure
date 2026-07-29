extends Control

signal volver

@onready var slider_musica = $PanelOpciones/SliderMusica
@onready var slider_efectos = $PanelOpciones/SliderEfectos
@onready var boton_resetear = $PanelOpciones/BotonResetear
@onready var boton_volver = $PanelOpciones/BotonVolver

@onready var panel_confirmacion = $PanelConfirmacionReset
@onready var boton_confirmar = $PanelConfirmacionReset/BotonConfirmar
@onready var boton_cancelar = $PanelConfirmacionReset/BotonCancelar

func _ready():
	slider_musica.value = Controladorglobal.volumen_musica
	slider_musica.value_changed.connect(Controladorglobal.cambiar_musica)
	
	slider_efectos.value = Controladorglobal.volumen_efectos
	slider_efectos.value_changed.connect(Controladorglobal.cambiar_efectos)
	
	boton_resetear.pressed.connect(_on_resetear_pressed)
	boton_confirmar.pressed.connect(_on_confirmar_reset)
	boton_cancelar.pressed.connect(_on_cancelar_reset)
	boton_volver.pressed.connect(_on_volver_pressed)
	panel_confirmacion.visible = false

func _on_resetear_pressed():
	panel_confirmacion.visible = true

func _on_confirmar_reset():
	Controladorglobal.reiniciar_todo()
	panel_confirmacion.visible = false

func _on_cancelar_reset():
	panel_confirmacion.visible = false

func _on_volver_pressed():
	volver.emit()
	visible = false
