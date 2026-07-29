extends CharacterBody2D
class_name Personaje  # <-- CLASE: ahora el script define explícitamente la clase "Personaje"
@export var apariencias: Array[SpriteFrames]
signal personaje_muerto
signal personaje_dano(vida_actual: int)

const SPEED = 160.0
const JUMP_VELOCITY = -280.0

@onready var anim = $Sprite2D
@export var area_2d: Area2D
@export var material_personajerojo: ShaderMaterial


# ----------------- ATRIBUTOS -----------------
@export var vida_maxima: int = 1          # Vida máxima del personaje (1 = muere al primer golpe)
var vida_actual: int                       # Vida actual (se inicializa en _ready)
@export var nombre_personaje: String = "Jugador"
var puntos_extra: int = 0                  # Puntos adicionales distintos al Contador global
var _muerto: bool
var _invulnerable: bool = false

# Objeto que se creará dinámicamente en _ready()
var _timer_invulnerabilidad: Timer

# ----------------- FUNCIONES (ciclo de vida de Godot) -----------------
func _ready():
	add_to_group("player")
	area_2d.body_entered.connect(_on_area_2d_body_entered)
	vida_actual = vida_maxima
	
	if apariencias.size() > 0:
		anim.sprite_frames = apariencias[Controladorglobal.personaje_seleccionado]
		anim.play("Idle")
	
	_timer_invulnerabilidad = Timer.new()
	_timer_invulnerabilidad.wait_time = 1.0
	_timer_invulnerabilidad.one_shot = true
	_timer_invulnerabilidad.timeout.connect(_on_invulnerabilidad_terminada)
	add_child(_timer_invulnerabilidad)
func _process(_delta: float) -> void:
	$Label.text = str("Puntos:", Contador.puntos)

func _physics_process(delta: float) -> void:
	if _muerto:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
		anim.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	move_and_slide()
	if !is_on_floor():
		anim.play("Jump ")
	elif direction != 0:
		anim.play("walk")
	else:
		anim.play("Idle")
func activar_invulnerabilidad_temporal(duracion: float = 0.3):
	_invulnerable = true
	await get_tree().create_timer(duracion).timeout
	_invulnerable = false
func _on_area_2d_body_entered(_body: Node2D) -> void:
	if _invulnerable:
		return
	recibir_dano(1)

# ----------------- FUNCIONES NUEVAS (métodos propios de la clase Personaje) -----------------
func recibir_dano(cantidad: int) -> void:
	if _muerto:
		return
	vida_actual -= cantidad
	personaje_dano.emit(vida_actual)
	if vida_actual <= 0:
		morir()
	else:
		_invulnerable = true
		_timer_invulnerabilidad.start()
func morir() -> void:
	anim.material = material_personajerojo
	_muerto = true
	Contador.reiniciar()
	anim.stop()
	personaje_muerto.emit()
	Controladorglobal.sumar_muerte()  # <- nuevo
func curar(cantidad: int) -> void:
	vida_actual = min(vida_actual + cantidad, vida_maxima)

func sumar_puntos_extra(cantidad: int) -> void:
	puntos_extra += cantidad

func obtener_estado() -> String:
	return "%s | Vida: %d/%d | Puntos extra: %d" % [nombre_personaje, vida_actual, vida_maxima, puntos_extra]

func reiniciar_personaje() -> void:
	_muerto = false
	vida_actual = vida_maxima
	_invulnerable = false
	anim.material = null

func _on_invulnerabilidad_terminada() -> void:
	_invulnerable = false
