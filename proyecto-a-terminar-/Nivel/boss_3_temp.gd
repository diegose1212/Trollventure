extends CharacterBody2D
 
# ================== CONFIGURACION ==================
@export var velocidad: float = 300.0
@export var vida_maxima: int = 1
@export var tiempo_invencible: float = 1       # segundos que parpadea sin recibir daño
@export var fuerza_rebote: float = 300.0          # que tan fuerte rebota el jugador al golpearlo
@export var escena_siguiente_nivel: String = "res://Nivel/nivel_4.tscn"  # <- configurable por instancia
@export var es_ultimo_jefe: bool = false
@export var ruta_pantalla_final: String = ""
# ================== ESTADOS ==================
enum Estado { DESPERTANDO, PATRULLANDO, MURIENDO, MUERTO }
var estado_actual: Estado = Estado.DESPERTANDO
@export var numero_nivel: int = 1
var vida_actual: int
var direccion: int = -1   # -1 = izquierda, 1 = derecha
var invencible: bool = false
 
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_cabeza: Area2D = $AreaCabeza
@onready var area_cuerpo: Area2D = $AreaCuerpo
@onready var area_deteccion: Area2D = $AreaDeteccion
 
 
func _ready():
	vida_actual = vida_maxima
	sprite.play("idle")
	sprite.animation_finished.connect(_on_animation_finished)
	area_cabeza.body_entered.connect(_on_area_cabeza_body_entered)
	area_cuerpo.body_entered.connect(_on_area_cuerpo_body_entered)
	area_deteccion.body_entered.connect(_on_area_deteccion_body_entered)
 
 
func _physics_process(_delta):
	match estado_actual:
		Estado.PATRULLANDO:
			patrullar()
		_:
			velocity.x = 0
 
	move_and_slide()
 
 
# --------- Movimiento de derecha a izquierda ---------
func patrullar():
	if is_on_wall_only():
		invertir_direccion()
 
	velocity.x = direccion * velocidad
 
 
func invertir_direccion():
	direccion *= -1
	sprite.flip_h = direccion == 1
 
 
# --------- Animaciones ---------
func _on_animation_finished():
	if sprite.animation == "die" and estado_actual == Estado.MURIENDO:
		estado_actual = Estado.MUERTO
		terminar_nivel()
 
 
# --------- Deteccion de proximidad ---------
func _on_area_deteccion_body_entered(body: Node):
	if estado_actual != Estado.DESPERTANDO:
		return
	if not body.is_in_group("player"):
		return
	estado_actual = Estado.PATRULLANDO
	sprite.play("walk")
 
 
# --------- Recibir daño ---------
func recibir_dano(cantidad: int = 1):
	if invencible or estado_actual == Estado.MURIENDO or estado_actual == Estado.MUERTO:
		return
 
	vida_actual -= cantidad
 
	if vida_actual <= 0:
		morir()
	else:
		parpadear()
 
 
func parpadear():
	invencible = true
	var tween = create_tween()
	tween.set_loops(6)
	tween.tween_property(sprite, "modulate:a", 0.3, 0.1)
	tween.tween_property(sprite, "modulate:a", 1.0, 0.1)
 
	await get_tree().create_timer(tiempo_invencible).timeout
	invencible = false
	sprite.modulate.a = 1.0
 
 
func morir():
	estado_actual = Estado.MURIENDO
	velocity.x = 0
	sprite.play("die")
 
 
# --------- Deteccion de pisoton en la cabeza ---------
func _on_area_cabeza_body_entered(body: Node):
	if not body.is_in_group("player"):
		return
	if not (body is CharacterBody2D):
		return
	if body.velocity.y <= 0:
		return
 
	recibir_dano(1)
 
	body.velocity.y = -fuerza_rebote
	if body.has_method("rebote_pisoton"):
		body.rebote_pisoton()
	if body.has_method("activar_invulnerabilidad_temporal"):
		body.activar_invulnerabilidad_temporal(0.3)
 
# --------- Contacto lateral ---------
func _on_area_cuerpo_body_entered(body: Node):
	if not body.is_in_group("player"):
		return
	if not (body is CharacterBody2D):
		return
 
	var dir = sign(body.global_position.x - global_position.x)
	if dir == 0:
		dir = 1
 
	if body.has_method("aplicar_rebote"):
		body.aplicar_rebote(dir * fuerza_rebote)
	else:
		body.velocity.x = dir * fuerza_rebote
 
 
# --------- Fin de nivel ---------
func terminar_nivel():
	get_tree().call_group("victory_ui", "mostrar")
	Controladorglobal.actualizar_nivel(numero_nivel + 1)  # desbloquea el siguiente
	if es_ultimo_jefe:
		get_tree().change_scene_to_file(ruta_pantalla_final)
	elif escena_siguiente_nivel != "":
		get_tree().change_scene_to_file(escena_siguiente_nivel)
