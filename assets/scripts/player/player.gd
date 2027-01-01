extends CharacterBody2D
# =============================================================================
# player.gd
# - Movimiento 4 direcciones (teclado + joystick).
# - Al bloquearse o dejar de moverse: animación en el FRAME 1 de la última
#   dirección (frame de reposo del sprite).
# - Al moverse: reanuda la animación aunque sea la misma que estaba congelada.
# =============================================================================

@export var velocidad: float = 300.0
@export var dialogo_activo: bool = false

@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
@onready var dialogo = $Camera2D/ui_dialogue

const VELOCIDAD_NORMAL: float = 300.0
const VELOCIDAD_RAPIDA: float = 450.0
# Frame de reposo del sprite (el que tiene el jugador quieto en esa dirección).
const FRAME_REPOSO: int = 1

# Última dirección en la que se movió (para congelar animación al bloquear).
var _ultima_direccion: Vector2 = Vector2.DOWN
var ui_options: Control = null

# True si ya se aplicó el "frame reposo + stop" en el estado actual.
var _anim_congelada: bool = false


func _ready() -> void:
	add_to_group('player')
	if anim == null:
		push_warning("player.gd: no se encontró el nodo 'AnimatedSprite2D'.")
	ui_options = find_child("ui_options", true, false)
	if ui_options == null:
		push_warning("player.gd: no se encontró 'ui_options'. No se podrá abrir el menú de opciones.")
	else:
		print("[player.gd] ui_options encontrado en: ", ui_options.get_path())


func _physics_process(_delta: float) -> void:
	
	if Input.is_action_just_pressed('ui_z'):
		print(Autoload.vars['inicio'])
	
	
	var direccion := Vector2.ZERO

	# Visibilidad del diálogo: visible si hay diálogo, text_charlar o text_accion.
	var dlg_visible = (Autoload.dialogue == true) or (Autoload.text_charlar == true) or (Autoload.text_accion == true)
	dialogo.visible = dlg_visible

	if Autoload.player_moved == true:
		_anim_congelada = false
		if Input.is_action_pressed("ui_speed"):
			velocidad = VELOCIDAD_RAPIDA
		else:
			velocidad = VELOCIDAD_NORMAL

		if not dialogo_activo:
			var dir_teclado := _solo_cuatro_direcciones(
				Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
			)
			var dir_joystick: Vector2 = Autoload.joystick_direction

			if dir_teclado != Vector2.ZERO:
				direccion = dir_teclado
			else:
				direccion = dir_joystick

		velocity = direccion * velocidad
		move_and_slide()

		if direccion != Vector2.ZERO:
			# Moviéndose: animación normal.
			_ultima_direccion = direccion
			_actualizar_animacion(direccion)
		else:
			# Quieto: congelar en frame reposo de la última dirección.
			_congelar_animacion_en_direccion(_ultima_direccion)
	else:
		# Bloqueado (diálogo): congelar en frame reposo de la última dirección.
		velocity = Vector2.ZERO
		_congelar_animacion_en_direccion(_ultima_direccion)


func _solo_cuatro_direcciones(direccion: Vector2) -> Vector2:
	if direccion == Vector2.ZERO:
		return Vector2.ZERO
	if absf(direccion.x) >= absf(direccion.y):
		return Vector2(signf(direccion.x), 0.0)
	return Vector2(0.0, signf(direccion.y))


func _anim_de_direccion(direccion: Vector2) -> String:
	if direccion.x > 0.0:
		return "walk_right"
	elif direccion.x < 0.0:
		return "walk_left"
	elif direccion.y > 0.0:
		return "walk_down"
	elif direccion.y < 0.0:
		return "walk_up"
	return "walk_down"


func _actualizar_animacion(direccion: Vector2) -> void:
	if anim == null:
		return
	var nombre = _anim_de_direccion(direccion)
	# Si cambia de animación → play. Si es la misma pero estaba detenida
	# (congelada en frame reposo) → play también.
	if anim.animation != nombre:
		anim.play(nombre)
	elif not anim.is_playing():
		anim.play(nombre)


func _congelar_animacion_en_direccion(direccion: Vector2) -> void:
	if anim == null or _anim_congelada:
		return
	var nombre = _anim_de_direccion(direccion)
	if anim.animation != nombre:
		anim.play(nombre)
	anim.frame = FRAME_REPOSO
	anim.stop()
	_anim_congelada = true
