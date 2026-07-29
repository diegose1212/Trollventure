extends CharacterBody2D
class_name Enemigo  # <-- CLASE: define explícitamente la clase "Enemigo"

@export var animacion: AnimatedSprite2D
@export var zona_golpe: Area2D  # <-- NUEVO: Area2D arriba del enemigo para detectar aplastado

const Amplitud = 30.0
const Velocidad = 2.0

# ----------------- ATRIBUTOS -----------------
@export var nombre_enemigo: String = "Enemigo"
@export var vida_maxima: int = 1
@export var puntos_al_morir: int = 10
@export var velocidad_horizontal: float = 40.0

var vida_actual: int
var posicion_inicial_y: float
var tiempo: float = 0.0
var _activo: bool = true
var _timer_muerte: Timer

# ----------------- FUNCIONES (ciclo de vida de Godot) -----------------
func _ready():
	vida_actual = vida_maxima
	posicion_inicial_y = position.y
	animacion.play("Run")

	_timer_muerte = Timer.new()
	_timer_muerte.wait_time = 0.6
	_timer_muerte.one_shot = true
	_timer_muerte.timeout.connect(_on_timer_muerte_terminado)
	add_child(_timer_muerte)

	# NUEVO: conectar la señal de la zona de golpe (si está asignada)
	if zona_golpe:
		zona_golpe.body_entered.connect(_on_zona_golpe_body_entered)

func _physics_process(delta):
	if not _activo:
		return

	tiempo += delta
	position.y = posicion_inicial_y + sin(tiempo * Velocidad) * Amplitud

	# Si choca con una pared, invierte la dirección y voltea el sprite
	if is_on_wall():
		velocidad_horizontal = -velocidad_horizontal
		animacion.flip_h = velocidad_horizontal < 0

	velocity.x = velocidad_horizontal
	move_and_slide()

# ----------------- FUNCIONES NUEVAS -----------------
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

func obtener_estado() -> String:
	return "%s | Vida: %d/%d | Activo: %s" % [nombre_enemigo, vida_actual, vida_maxima, str(_activo)]

func reiniciar() -> void:
	vida_actual = vida_maxima
	tiempo = 0.0
	_activo = true
	posicion_inicial_y = position.y
	animacion.play("Run")

func _on_timer_muerte_terminado() -> void:
	queue_free()

# NUEVO: se activa cuando el jugador entra en la zona de golpe (aplastado)
func _on_zona_golpe_body_entered(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		recibir_dano(1)
		if body.has_method("rebotar"):
			body.rebotar()  # opcional: pequeño salto al aplastar
