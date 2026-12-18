extends CharacterBody2D

## Velocidad del jugador en píxeles por segundo.
@export var velocidad: float = 300.0

## Si es true el jugador no se mueve (se vinculará al autoload de diálogos).
@export var dialogo_activo: bool = false

## Sprite animado con las animaciones: idle, walk_right, walk_left, walk_down, walk_up.
@onready var anim: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D

## interfaz de dialogo
@onready var dialogo = $Camera2D/ui_dialogue





func _ready() -> void:
	if anim == null:
		push_warning("player.gd: no se encontró el nodo 'AnimatedSprite2D'.")


func _physics_process(_delta: float) -> void:
	var direccion := Vector2.ZERO
	
	#activar dialogo
	if Autoload.dialogue ==true:
		dialogo.visible=true
	if Autoload.dialogue ==false:
		dialogo.visible=false
	
	
	
	
	
	
	if Input.is_action_pressed("ui_speed"):
		velocidad = 450.0
	else:
		velocidad = 300.0
	
	if not dialogo_activo:
		# get_vector ya normaliza la diagonal: moverse en diagonal no es más rápido.
		direccion = _solo_cuatro_direcciones(
			Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		)

	velocity = direccion * velocidad
	move_and_slide()
	_actualizar_animacion(direccion)


## Convierte el vector de input en uno de los 4 ejes (sin diagonales).
## En un empate (diagonal exacta) manda el eje horizontal.
func _solo_cuatro_direcciones(direccion: Vector2) -> Vector2:
	if direccion == Vector2.ZERO:
		return Vector2.ZERO

	if absf(direccion.x) >= absf(direccion.y):
		return Vector2(signf(direccion.x), 0.0)

	return Vector2(0.0, signf(direccion.y))


func _actualizar_animacion(direccion: Vector2) -> void:
	if anim == null:
		return

	var nombre := "idle"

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
