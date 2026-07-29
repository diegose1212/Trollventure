extends CharacterBody2D
class_name Goblin  # <-- CLASE: define explícitamente la clase "Goblin"

const GoblinRun = 90
const Gravedad = 98

@export var animacion: AnimatedSprite2D

# ----------------- ATRIBUTOS -----------------
@export var nombre_goblin: String = "Goblin"
@export var vida_maxima: int = 1           # Vida del goblin
@export var puntos_al_morir: int = 5       # Puntos que otorga al jugador al morir
@export var dano_al_jugador: int = 1       # Daño que inflige al contacto

var vida_actual: int
var _activo: bool = true                   # Controla si el goblin sigue en juego

# Objeto creado dinámicamente: Timer para eliminar el nodo tras morir
var _timer_muerte: Timer

# ----------------- FUNCIONES (ciclo de vida de Godot) -----------------
func _ready():
	vida_actual = vida_maxima
	velocity.x = GoblinRun
	animacion.play("Run")

	# ----------------- OBJETO -----------------
	# Creamos un objeto Timer que espera antes de eliminar al goblin,
	# dando tiempo a que se vea la animación de muerte.
	_timer_muerte = Timer.new()
	_timer_muerte.wait_time = 0.5
	_timer_muerte.one_shot = true
	_timer_muerte.timeout.connect(_on_timer_muerte_terminado)
	add_child(_timer_muerte)

func _physics_process(_delta):
	if not _activo:
		return

	velocity.y += Gravedad

	if is_on_wall():
		velocity.x = -velocity.x
		animacion.flip_h = velocity.x < 0

	move_and_slide()

# ----------------- FUNCIONES NUEVAS (métodos propios de la clase Goblin) -----------------
func recibir_dano(cantidad: int) -> void:
	if not _activo:
		return
	vida_actual -= cantidad
	if vida_actual <= 0:
		morir()

func morir() -> void:
	_activo = false
	velocity = Vector2.ZERO
	animacion.stop()
	_timer_muerte.start()

func obtener_puntos() -> int:
	return puntos_al_morir

func obtener_dano() -> int:
	return dano_al_jugador

func obtener_estado() -> String:
	return "%s | Vida: %d/%d | Activo: %s" % [nombre_goblin, vida_actual, vida_maxima, str(_activo)]

func reiniciar() -> void:
	vida_actual = vida_maxima
	_activo = true
	velocity.x = GoblinRun
	animacion.play("Run")

func _on_timer_muerte_terminado() -> void:
	queue_free()  # Elimina el nodo de la escena
