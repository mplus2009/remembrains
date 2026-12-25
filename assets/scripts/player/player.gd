extends CharacterBody2D
# =============================================================================
# PLAYER.GD
# Script del jugador. Gestiona movimiento en 4 direcciones (teclado + joystick),
# animaciones, velocidad variable y visibilidad del diálogo.
# =============================================================================


# -----------------------------------------------------------------------------
# PROPIEDADES EXPORTADAS (editables desde el Inspector)
# -----------------------------------------------------------------------------

## Velocidad del jugador en píxeles por segundo.
@export var velocidad: float = 300.0

## Si es true el jugador no se mueve (se vincula al autoload de diálogos).
@export var dialogo_activo: bool = false


# -----------------------------------------------------------------------------
# REFERENCIAS A NODOS
# -----------------------------------------------------------------------------

## Sprite animado con las animaciones: idle, walk_right, walk_left,
## walk_down, walk_up.
@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D

## Interfaz de diálogo (hija de la cámara).
@onready var dialogo = $Camera2D/ui_dialogue


# -----------------------------------------------------------------------------
# CONSTANTES
# -----------------------------------------------------------------------------

## Velocidad normal del jugador (sin pulsar "ui_speed").
const VELOCIDAD_NORMAL: float = 300.0

## Velocidad rápida cuando se mantiene pulsada la acción "ui_speed".
const VELOCIDAD_RAPIDA: float = 450.0


# -----------------------------------------------------------------------------
# CICLO DE VIDA
# -----------------------------------------------------------------------------

func _ready() -> void:
	# Aviso si falta el AnimatedSprite2D (evita errores silenciosos raros).
	if anim == null:
		push_warning("player.gd: no se encontró el nodo 'AnimatedSprite2D'.")


# -----------------------------------------------------------------------------
# BUCLE FÍSICO (se ejecuta cada frame de física)
# -----------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	# Vector de movimiento resultante (se calculará más abajo).
	var direccion := Vector2.ZERO

	# --- Gestión de visibilidad del diálogo ---
	# Si el autoload indica que hay diálogo activo, mostramos la UI.
	if Autoload.dialogue == true:
		dialogo.visible = true
	# Si no hay diálogo, la ocultamos.
	if Autoload.dialogue == false:
		dialogo.visible = false

	# --- Velocidad: normal o rápida según input ---
	# Si el jugador mantiene pulsada la acción de correr, usa la velocidad rápida.
	if Input.is_action_pressed("ui_speed"):
		velocidad = VELOCIDAD_RAPIDA
	else:
		velocidad = VELOCIDAD_NORMAL

	# --- Cálculo de la dirección de movimiento ---
	# Solo se mueve si el diálogo no está activo.
	if not dialogo_activo:
		# 1) Leemos el input de teclado y lo reducimos a 4 direcciones.
		#    get_vector normaliza la diagonal: moverse en diagonal no es más rápido.
		var dir_teclado := _solo_cuatro_direcciones(
			Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		)

		# 2) Leemos la dirección que escribe el joystick en el Autoload.
		var dir_joystick: Vector2 = Autoload.joystick_direction

		# 3) Prioridad: si hay input de teclado, mandamos teclado;
		#    si no, usamos la dirección del joystick.
		if dir_teclado != Vector2.ZERO:
			direccion = dir_teclado
		else:
			direccion = dir_joystick

	# --- Aplicar movimiento al CharacterBody2D ---
	velocity = direccion * velocidad
	move_and_slide()

	# --- Actualizar animación según la dirección ---
	_actualizar_animacion(direccion)


# -----------------------------------------------------------------------------
# UTILIDADES DE MOVIMIENTO
# -----------------------------------------------------------------------------

## Convierte el vector de input en uno de los 4 ejes (sin diagonales).
## En un empate (diagonal exacta) manda el eje horizontal.
func _solo_cuatro_direcciones(direccion: Vector2) -> Vector2:
	# Sin input → sin movimiento.
	if direccion == Vector2.ZERO:
		return Vector2.ZERO

	# Si el eje X domina (o empata), movemos horizontalmente.
	if absf(direccion.x) >= absf(direccion.y):
		return Vector2(signf(direccion.x), 0.0)

	# Si no, movemos verticalmente.
	return Vector2(0.0, signf(direccion.y))


# -----------------------------------------------------------------------------
# UTILIDADES DE ANIMACIÓN
# -----------------------------------------------------------------------------

## Reproduce la animación correcta según el vector de dirección.
## Prioriza idle cuando no hay movimiento y usa "walk_*" según el eje.
func _actualizar_animacion(direccion: Vector2) -> void:
	# Sin sprite no se puede animar nada.
	if anim == null:
		return

	# Animación por defecto: idle (parado).
	var nombre := "idle"

	# Elegimos la animación según la dirección (solo 4 ejes posibles).
	if direccion.x > 0.0:
		nombre = "walk_right"
	elif direccion.x < 0.0:
		nombre = "walk_left"
	elif direccion.y > 0.0:
		nombre = "walk_down"
	elif direccion.y < 0.0:
		nombre = "walk_up"

	# Solo cambia si la animación es distinta, así no se reinicia a cada frame.
	if anim.animation != nombre:
		anim.play(nombre)
