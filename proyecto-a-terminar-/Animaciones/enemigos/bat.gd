extends CharacterBody2D

# --- Configuración ---
@export var velocidad: float = 120.0
@export var radio_deteccion: float = 300.0
@export var angulo_vision: float = 0.3  # entre -1 y 1, qué tan "de frente" debe estar para verlo (1 = mirada perfecta, 0 = 90°)

# --- Referencias ---
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_deteccion: Area2D = $AreaDeteccion

var jugador: Node2D = null

enum Estado { PERSIGUIENDO, ESCONDIDO }
var estado_actual: Estado = Estado.PERSIGUIENDO


func _ready() -> void:
	add_to_group("enemigos")
	area_deteccion.body_entered.connect(_on_area_deteccion_body_entered)
	area_deteccion.body_exited.connect(_on_area_deteccion_body_exited)
	sprite.play("perseguir")


func _on_area_deteccion_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		jugador = body


func _on_area_deteccion_body_exited(body: Node2D) -> void:
	if body == jugador:
		jugador = null


func _physics_process(_delta: float) -> void:
	if jugador == null:
		velocity = Vector2.ZERO
		cambiar_estado(Estado.PERSIGUIENDO)
		move_and_slide()
		return

	var observado := jugador_me_esta_mirando()

	if observado:
		cambiar_estado(Estado.ESCONDIDO)
		velocity = Vector2.ZERO
	else:
		cambiar_estado(Estado.PERSIGUIENDO)
		var direccion := (jugador.global_position - global_position).normalized()
		velocity = direccion * velocidad
		sprite.flip_h = direccion.x < 0

	move_and_slide()


func jugador_me_esta_mirando() -> bool:
	# Dirección desde el jugador hacia el Boo
	var direccion_hacia_boo := (global_position - jugador.global_position).normalized()

# Hacia dónde mira el jugador, según su sprite
# Hacia dónde mira el jugador, según su sprite
	var sprite_jugador: AnimatedSprite2D = jugador.get_node("Sprite2D")
	var jugador_mirando_hacia := Vector2.LEFT if sprite_jugador.flip_h else Vector2.RIGHT

	var producto_punto := jugador_mirando_hacia.dot(direccion_hacia_boo)
	return producto_punto > angulo_vision


func cambiar_estado(nuevo_estado: Estado) -> void:
	if nuevo_estado == estado_actual:
		return
	estado_actual = nuevo_estado
	if estado_actual == Estado.ESCONDIDO:
		sprite.play("esconderse")
	else:
		sprite.play("perseguir")
