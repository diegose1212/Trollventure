extends Node
class_name ContadorNodo  # <-- CLASE: define explícitamente la clase "ContadorNodo"

signal puntos_actualizados(nuevos_puntos: int)  # Se emite cada vez que cambian los puntos
signal puntos_maximos_alcanzados                 # Se emite al llegar al máximo

# ----------------- ATRIBUTOS -----------------
@export var puntos_maximos: int = 999    # Límite máximo de puntos
@export var nombre_contador: String = "Contador Principal"

var puntos: int = 0
var puntos_anteriores: int = 0           # Guarda los puntos antes del último cambio
var _activo: bool = true                 # Si es falso, no se pueden sumar puntos

# Objeto creado dinámicamente: Timer para guardar los puntos periódicamente
var _timer_guardado: Timer

# ----------------- FUNCIONES (ciclo de vida de Godot) -----------------
func _ready():
	# ----------------- OBJETO -----------------
	# Creamos un Timer que cada 5 segundos guarda los puntos actuales
	# en puntos_anteriores como respaldo.
	_timer_guardado = Timer.new()
	_timer_guardado.wait_time = 5.0
	_timer_guardado.one_shot = false
	_timer_guardado.timeout.connect(_on_guardado_tick)
	add_child(_timer_guardado)
	_timer_guardado.start()

# ----------------- FUNCIÓN ORIGINAL -----------------
func reiniciar() -> void:
	puntos_anteriores = puntos
	puntos = 0
	puntos_actualizados.emit(puntos)

# ----------------- FUNCIONES NUEVAS (métodos propios de la clase Contador) -----------------
func sumar(cantidad: int) -> void:
	if not _activo:
		return
	puntos = min(puntos + cantidad, puntos_maximos)
	puntos_actualizados.emit(puntos)
	if puntos >= puntos_maximos:
		puntos_maximos_alcanzados.emit()

func restar(cantidad: int) -> void:
	puntos = max(puntos - cantidad, 0)
	puntos_actualizados.emit(puntos)

func activar() -> void:
	_activo = true

func desactivar() -> void:
	_activo = false

func obtener_puntos() -> int:
	return puntos

func obtener_estado() -> String:
	return "%s | Puntos: %d/%d | Activo: %s" % [nombre_contador, puntos, puntos_maximos, str(_activo)]

func _on_guardado_tick() -> void:
	puntos_anteriores = puntos
