extends Control

@export var apariencias: Array[SpriteFrames]
@export var menu: PackedScene
@export var musica_de_esta_escena: AudioStream
@export var costos_personajes: Array[int] = [0, 50, 100]  # ajusta los costos a su gusto

@onready var preview = $AnimatedSprite2D
@onready var nombre = $Nombre
@onready var label_monedas = $LabelMonedas
@onready var label_mensaje = $LabelMensaje

@onready var fondo_confirmacion = $FondoConfirmacion
@onready var panel_confirmacion = $PanelConfirmacion
@onready var label_pregunta = $PanelConfirmacion/LabelPregunta
@onready var boton_confirmar = $PanelConfirmacion/BotonConfirmar
@onready var boton_cancelar = $PanelConfirmacion/BotonCancelar

var personaje := 0
var _indice_pendiente_compra := -1
var nombres_personajes := ["Personaje 1", "Personaje 2", "Personaje 3"]

@onready var botones_personaje = [$HBoxContainer/Personaje1, $HBoxContainer/Personaje2, $HBoxContainer/Personaje3]

func _ready():
	ControladorMusica.reproducir(musica_de_esta_escena)
	label_mensaje.visible = false
	fondo_confirmacion.visible = false
	panel_confirmacion.visible = false
	
	boton_confirmar.pressed.connect(_on_confirmar_compra)
	boton_cancelar.pressed.connect(_on_cancelar_compra)
	
	_actualizar_botones_bloqueo()
	_actualizar_label_monedas()
	seleccionar_personaje(0)

func _actualizar_label_monedas():
	label_monedas.text = "Monedas: %d" % Controladorglobal.monedas_totales

func _actualizar_botones_bloqueo():
	for i in botones_personaje.size():
		var boton = botones_personaje[i]
		var desbloqueado = Controladorglobal.personajes_desbloqueados[i]
		boton.modulate = Color(1, 1, 1, 1) if desbloqueado else Color(0.5, 0.5, 0.5, 1)

func seleccionar_personaje(indice: int):
	if not Controladorglobal.personajes_desbloqueados[indice]:
		_intentar_comprar(indice)
		return
	
	personaje = indice
	preview.sprite_frames = apariencias[indice]
	preview.play("Idle")
	nombre.text = nombres_personajes[indice]

func _intentar_comprar(indice: int):
	var costo = costos_personajes[indice]
	if Controladorglobal.monedas_totales >= costo:
		_pedir_confirmacion(indice, costo)
	else:
		var faltan = costo - Controladorglobal.monedas_totales
		_mostrar_mensaje("Necesitas %d monedas más" % faltan)

func _pedir_confirmacion(indice: int, costo: int):
	_indice_pendiente_compra = indice
	label_pregunta.text = "¿Comprar %s por %d monedas?" % [nombres_personajes[indice], costo]
	fondo_confirmacion.visible = true
	panel_confirmacion.visible = true

func _on_confirmar_compra():
	fondo_confirmacion.visible = false
	panel_confirmacion.visible = false
	if _indice_pendiente_compra == -1:
		return
	
	var indice = _indice_pendiente_compra
	var costo = costos_personajes[indice]
	var comprado = Controladorglobal.comprar_personaje(indice, costo)
	if comprado:
		_actualizar_botones_bloqueo()
		_actualizar_label_monedas()
		seleccionar_personaje(indice)
		_mostrar_mensaje("¡%s desbloqueado!" % nombres_personajes[indice])
	
	_indice_pendiente_compra = -1

func _on_cancelar_compra():
	fondo_confirmacion.visible = false
	panel_confirmacion.visible = false
	_indice_pendiente_compra = -1

func _mostrar_mensaje(texto: String):
	label_mensaje.text = texto
	label_mensaje.visible = true
	await get_tree().create_timer(2.0).timeout
	label_mensaje.visible = false

func _on_personaje_1_pressed():
	seleccionar_personaje(0)

func _on_personaje_2_pressed():
	seleccionar_personaje(1)

func _on_personaje_3_pressed():
	seleccionar_personaje(2)

func _on_comenzar_pressed():
	if not Controladorglobal.personajes_desbloqueados[personaje]:
		return
	Controladorglobal.personaje_seleccionado = personaje  # <- corregido
	get_tree().change_scene_to_packed(menu)
