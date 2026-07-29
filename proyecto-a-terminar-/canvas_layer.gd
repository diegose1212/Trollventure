extends CanvasLayer
class_name HudVida  # <-- CLASE: define explícitamente la clase "HudVida"

@export var textura_corazon_lleno: Texture2D
@export var textura_corazon_vacio: Texture2D
@export var contenedor: HBoxContainer

# ----------------- ATRIBUTOS -----------------
@export var tamano_corazon: Vector2 = Vector2(32, 32)  # Tamaño de cada corazón
@export var visible_hud: bool = true                    # Controla si el HUD se muestra

var vida_actual: int = 0
var vida_maxima: int = 0

# Objeto creado dinámicamente: Timer para animación de parpadeo al recibir daño
var _timer_parpadeo: Timer

# ----------------- FUNCIONES (ciclo de vida de Godot) -----------------
func _ready():
	# ----------------- OBJETO -----------------
	# Creamos un Timer que hace parpadear el HUD brevemente al recibir daño.
	_timer_parpadeo = Timer.new()
	_timer_parpadeo.wait_time = 0.1
	_timer_parpadeo.one_shot = false
	_timer_parpadeo.timeout.connect(_on_parpadeo_tick)
	add_child(_timer_parpadeo)

# ----------------- FUNCIÓN ORIGINAL -----------------
func actualizar_vida(p_vida_actual: int, p_vida_maxima: int) -> void:
	vida_actual = p_vida_actual
	vida_maxima = p_vida_maxima

	for hijo in contenedor.get_children():
		hijo.queue_free()

	for i in range(vida_maxima):
		var corazon = TextureRect.new()
		corazon.texture = textura_corazon_lleno if i < vida_actual else textura_corazon_vacio
		corazon.custom_minimum_size = tamano_corazon
		contenedor.add_child(corazon)

# ----------------- FUNCIONES NUEVAS (métodos propios de la clase HudVida) -----------------
func mostrar() -> void:
	visible = true
	visible_hud = true

func ocultar_hud() -> void:
	visible = false
	visible_hud = false

func animar_dano() -> void:
	# Hace parpadear el contenedor 4 veces al recibir daño
	if _timer_parpadeo.is_stopped():
		contenedor.modulate.a = 1.0
		_timer_parpadeo.wait_time = 0.1
		_timer_parpadeo.start()
		await get_tree().create_timer(0.4).timeout
		_timer_parpadeo.stop()
		contenedor.modulate.a = 1.0

func reiniciar(p_vida_maxima: int) -> void:
	actualizar_vida(p_vida_maxima, p_vida_maxima)

func obtener_estado() -> String:
	return "HUD | Vida: %d/%d | Visible: %s" % [vida_actual, vida_maxima, str(visible_hud)]

func _on_parpadeo_tick() -> void:
	# Alterna la opacidad del contenedor para el efecto de parpadeo
	if contenedor.modulate.a == 1.0:
		contenedor.modulate.a = 0.2
	else:
		contenedor.modulate.a = 1.0
