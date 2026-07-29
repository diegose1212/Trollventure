extends Control

@onready var barra_progreso = $ProgressBar

var _progreso := []

func _ready():
	ResourceLoader.load_threaded_request(ControladorCarga.ruta_escena_destino)

func _process(_delta):
	var estado = ResourceLoader.load_threaded_get_status(ControladorCarga.ruta_escena_destino, _progreso)
	
	match estado:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			barra_progreso.value = _progreso[0] * 100
		ResourceLoader.THREAD_LOAD_LOADED:
			var escena = ResourceLoader.load_threaded_get(ControladorCarga.ruta_escena_destino)
			get_tree().change_scene_to_packed(escena)
		ResourceLoader.THREAD_LOAD_FAILED:
			push_error("Error al cargar la escena: " + ControladorCarga.ruta_escena_destino)
