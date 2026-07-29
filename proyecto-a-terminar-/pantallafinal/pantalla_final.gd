extends Control

@onready var label_monedas = $LabelMonedas
@onready var label_muertes = $LabelMuertes
@onready var label_tiempo = $LabelTiempo
@onready var label_score = $LabelScore
@onready var boton_menu = $BotonMenuPrincipal

@export var ruta_menu_principal: String = ""

func _ready():
	label_monedas.text = "Monedas recolectadas: %d" % Controladorglobal.monedas_totales
	label_muertes.text = "Muertes totales: %d" % Controladorglobal.muertes_totales
	
	var minutos = int(Controladorglobal.tiempo_total_juego) / 60
	var segundos = int(Controladorglobal.tiempo_total_juego) % 60
	label_tiempo.text = "Tiempo: %02d:%02d" % [minutos, segundos]
	
	label_score.text = "Puntuación final: %d" % Controladorglobal.calcular_score()
	
	boton_menu.pressed.connect(_on_boton_menu_pressed)

func _on_boton_menu_pressed():
	if ruta_menu_principal != "":
		get_tree().change_scene_to_file(ruta_menu_principal)
