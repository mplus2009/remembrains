extends CharacterBody2D
# =============================================================================
# DEDO.gd
# Script del "dedo" del joystick táctil.
# Es un CharacterBody2D invisible que sigue la posición del toque en pantalla.
# Al moverse sobre las Area2D del joystick (Up, Down, Left, Rigth, Centro),
# dispara las señales body_entered / body_exited que el joystick escucha.
# =============================================================================


# -----------------------------------------------------------------------------
# PROPIEDADES
# -----------------------------------------------------------------------------

## Índice del toque activo (-1 si no hay ningún toque asignado).
## Se usa para soportar multitouch: solo seguimos UN dedo a la vez.
var touch_index: int = -1

## Posición "fuera de pantalla" a la que se envía el dedo cuando se suelta.
## Sirve para garantizar que salga de todas las Area2D del joystick.
const POSICION_FUERA_DE_PANTALLA: Vector2 = Vector2(-9999, -9999)


# -----------------------------------------------------------------------------
# CICLO DE VIDA
# -----------------------------------------------------------------------------

func _ready() -> void:
	# Empezamos fuera de pantalla para no activar nada por accidente al inicio.
	global_position = POSICION_FUERA_DE_PANTALLA

	# Desactivamos la gravedad y el movimiento físico:
	# este body no debe caer ni colisionar con el mundo, solo con las áreas
	# del joystick (que son Area2D y no frenan al body).
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	velocity = Vector2.ZERO


# -----------------------------------------------------------------------------
# ENTRADA (INPUT)
# -----------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	# --- Toque nuevo (dedo apoyado) ---
	if event is InputEventScreenTouch:
		# Si es un toque nuevo y no había ninguno asignado, lo capturamos.
		if event.pressed and touch_index == -1:
			touch_index = event.index
			global_position = event.position
		# Si es la suelta del toque que estamos siguiendo, lo liberamos.
		elif not event.pressed and event.index == touch_index:
			touch_index = -1
			global_position = POSICION_FUERA_DE_PANTALLA

	# --- Arrastre (dedo moviéndose por la pantalla) ---
	elif event is InputEventScreenDrag and event.index == touch_index:
		# Solo seguimos el arrastre del toque que capturamos.
		global_position = event.position


# -----------------------------------------------------------------------------
# MUEVAS FÍSICAS
# -----------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
		
	pass
