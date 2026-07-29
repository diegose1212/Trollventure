extends Node2D

@export var player: CharacterBody2D
@export var ruta_menu_niveles: String = ""  # ej: "res://menu/MenuNiveles.tscn"
@export var musica_de_esta_escena: AudioStream
@onready var menu_pausa = $MenuPausa  # agrega el nodo MenuPausa a esta escena

func _ready():
	ControladorMusica.reproducir(musica_de_esta_escena)
	if player:
		player.personaje_muerto.connect(_on_personaje_muerto)
	
	menu_pausa.reanudar.connect(_on_menu_reanudar)
	menu_pausa.reiniciar.connect(_on_menu_reiniciar)
	menu_pausa.salir.connect(_on_menu_salir)
func _process(delta):
	Controladorglobal.acumular_tiempo(delta)
func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):  # tecla ESC por defecto
		if menu_pausa.visible:
			menu_pausa.ocultar()
		else:
			menu_pausa.mostrar()

func _on_personaje_muerto():
	await get_tree().create_timer(1.0).timeout
	get_tree().reload_current_scene()

func _on_menu_reanudar():
	pass  # no necesita hacer nada extra, el menú ya se oculta y despausa solo

func _on_menu_reiniciar():
	get_tree().reload_current_scene()

func _on_menu_salir():
	if ruta_menu_niveles != "":
		ControladorCarga.ir_a_escena(ruta_menu_niveles)
	else:
		get_tree().change_scene_to_file(ruta_menu_niveles)
