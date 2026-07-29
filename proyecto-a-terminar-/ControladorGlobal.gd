extends Node

var personaje_seleccionado := 0
var monedas_totales: int = 0
var muertes_totales: int = 0
var tiempo_total_juego: float = 0.0
var volumen_musica: float = 100
var volumen_efectos: float = 100
var nivel_alcanzado: int = 1
var personajes_desbloqueados: Array[bool] = [true, false, false]  # ajusta según cuántos personajes tengan

const RUTA_CONFIG = "user://configuracion.cfg"

var _ultimo_puntos_visto := 0

func _ready():
	Contador.puntos_actualizados.connect(_on_puntos_actualizados)
	cargar_configuracion()
	

func _on_puntos_actualizados(nuevos_puntos: int):
	if nuevos_puntos > _ultimo_puntos_visto:
		monedas_totales += (nuevos_puntos - _ultimo_puntos_visto)
		guardar_progreso()
	_ultimo_puntos_visto = nuevos_puntos

func sumar_muerte():
	muertes_totales += 1
	guardar_progreso()

func acumular_tiempo(delta: float):
	tiempo_total_juego += delta

func actualizar_nivel(numero_nivel: int):
	if numero_nivel > nivel_alcanzado:
		nivel_alcanzado = numero_nivel
		guardar_progreso()

func comprar_personaje(indice: int, costo: int) -> bool:
	if personajes_desbloqueados[indice]:
		return false
	if monedas_totales < costo:
		return false
	monedas_totales -= costo
	personajes_desbloqueados[indice] = true
	guardar_progreso()
	return true

func calcular_score() -> int:
	var puntos_monedas = monedas_totales * 10
	var penalizacion_muertes = muertes_totales * 15
	var bonus_tiempo = max(0, 600 - int(tiempo_total_juego)) * 2
	return max(0, puntos_monedas - penalizacion_muertes + bonus_tiempo)

func reiniciar_todo():
	monedas_totales = 0
	muertes_totales = 0
	tiempo_total_juego = 0.0
	nivel_alcanzado = 1
	personajes_desbloqueados = [true, false, false]
	_ultimo_puntos_visto = 0
	guardar_progreso()

# --- AUDIO ---
func cambiar_musica(valor: float):
	volumen_musica = valor
	var bus = AudioServer.get_bus_index("Musica")
	if valor == 0:
		AudioServer.set_bus_volume_db(bus, -80)
	else:
		AudioServer.set_bus_volume_db(bus, linear_to_db(valor / 100.0))
	guardar_configuracion()

func cambiar_efectos(valor: float):
	volumen_efectos = valor
	var bus = AudioServer.get_bus_index("Efectos")
	if valor == 0:
		AudioServer.set_bus_volume_db(bus, -80)
	else:
		AudioServer.set_bus_volume_db(bus, linear_to_db(valor / 100.0))
	guardar_configuracion()

func aplicar_volumen_guardado():
	cambiar_musica(volumen_musica)
	cambiar_efectos(volumen_efectos)

func guardar_configuracion():
	var config = ConfigFile.new()
	config.load(RUTA_CONFIG)
	config.set_value("audio", "volumen_musica", volumen_musica)
	config.set_value("audio", "volumen_efectos", volumen_efectos)
	config.save(RUTA_CONFIG)

func guardar_progreso():
	var config = ConfigFile.new()
	config.load(RUTA_CONFIG)
	config.set_value("progreso", "nivel_alcanzado", nivel_alcanzado)
	config.set_value("progreso", "muertes_totales", muertes_totales)
	config.set_value("progreso", "monedas_totales", monedas_totales)
	config.set_value("progreso", "personajes_desbloqueados", personajes_desbloqueados)
	config.save(RUTA_CONFIG)

func cargar_configuracion():
	var config = ConfigFile.new()
	var error = config.load(RUTA_CONFIG)
	if error == OK:
		volumen_musica = config.get_value("audio", "volumen_musica", 100)
		volumen_efectos = config.get_value("audio", "volumen_efectos", 100)
		nivel_alcanzado = config.get_value("progreso", "nivel_alcanzado", 1)
		muertes_totales = config.get_value("progreso", "muertes_totales", 0)
		monedas_totales = config.get_value("progreso", "monedas_totales", 0)
		
		var array_cargado = config.get_value("progreso", "personajes_desbloqueados", [true, false, false])
		personajes_desbloqueados.assign(array_cargado)
	aplicar_volumen_guardado()
