extends Node2D
class_name GameManager  # <-- CLASE: define explícitamente la clase "GameManager"

@export var player: CharacterBody2D
@export var ui_vida: CanvasLayer

# ----------------- ATRIBUTOS -----------------
@export var nombre_nivel: String = "Nivel 1"    # Nombre del nivel actual
@export var tiempo_respawn: float = 1.0          # Segundos antes de reiniciar la escena
@export var musica_activa: bool = true           # Controla si hay música en el nivel

var _partida_activa: bool = false                # Indica si la partida está en curso
var intentos: int = 0                            # Veces que el jugador ha muerto

# Objeto creado dinámicamente: Timer para el reinicio de escena
var _timer_reinicio: Timer

# ----------------- FUNCIONES (ciclo de vida de Godot) -----------------
func _ready():
	_partida_activa = true

	if player:
		player.personaje_muerto.connect(_on_personaje_muerto)
		player.vida_cambiada.connect(_on_vida_cambiada)
		ui_vida.actualizar_vida(player.vida_actual, player.VIDA_MAXIMA)

	# ----------------- OBJETO -----------------
	# Creamos un Timer que espera antes de recargar la escena,
	# dando tiempo a ver la animación de muerte del jugador.
	_timer_reinicio = Timer.new()
	_timer_reinicio.wait_time = tiempo_respawn
	_timer_reinicio.one_shot = true
	_timer_reinicio.timeout.connect(_on_timer_reinicio_terminado)
	add_child(_timer_reinicio)

# ----------------- FUNCIONES ORIGINALES -----------------
func _on_vida_cambiada(vida_actual: int, vida_maxima: int) -> void:
	ui_vida.actualizar_vida(vida_actual, vida_maxima)

func _on_personaje_muerto() -> void:
	_partida_activa = false
	intentos += 1
	_timer_reinicio.start()

# ----------------- FUNCIONES NUEVAS (métodos propios de la clase GameManager) -----------------
func pausar_juego() -> void:
	get_tree().paused = true
	_partida_activa = false

func reanudar_juego() -> void:
	get_tree().paused = false
	_partida_activa = true

func reiniciar_nivel() -> void:
	Contador.reiniciar()
	get_tree().reload_current_scene()

func obtener_intentos() -> int:
	return intentos

func obtener_estado() -> String:
	return "%s | Activa: %s | Intentos: %d" % [nombre_nivel, str(_partida_activa), intentos]

func _on_timer_reinicio_terminado() -> void:
	reiniciar_nivel()
