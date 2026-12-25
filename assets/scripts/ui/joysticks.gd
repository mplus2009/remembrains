extends Control

# Direcciones activas (por si el dedo toca dos áreas a la vez)
var _activas := {
	"up": false,
	"down": false,
	"left": false,
	"right": false,
}

func _ready() -> void:
	#Conecta también los body_exited para saber cuándo se suelta
	$direcciones/up .body_exited.connect(_on_up_body_exited)
	$direcciones/down.body_exited.connect(_on_down_body_exited)
	$direcciones/left.body_exited.connect(_on_left_body_exited)
	$direcciones/rigth.body_exited.connect(_on_rigth_body_exited)

func _on_up_body_entered(_body: Node2D) -> void:
	_activas["up"] = true
	_actualizar_direccion()

func _on_down_body_entered(_body: Node2D) -> void:
	_activas["down"] = true
	_actualizar_direccion()

func _on_left_body_entered(_body: Node2D) -> void:
	_activas["left"] = true
	_actualizar_direccion()

func _on_rigth_body_entered(_body: Node2D) -> void:
	_activas["right"] = true
	_actualizar_direccion()

func _on_up_body_exited(_body: Node2D) -> void:
	_activas["up"] = false
	_actualizar_direccion()

func _on_down_body_exited(_body: Node2D) -> void:
	_activas["down"] = false
	_actualizar_direccion()

func _on_left_body_exited(_body: Node2D) -> void:
	_activas["left"] = false
	_actualizar_direccion()

func _on_rigth_body_exited(_body: Node2D) -> void:
	_activas["right"] = false
	_actualizar_direccion()

func _actualizar_direccion() -> void:
	var dir := Vector2.ZERO
	if _activas["up"]:
		dir += Vector2.UP
	if _activas["down"]:
		dir += Vector2.DOWN
	if _activas["left"]:
		dir += Vector2.LEFT
	if _activas["right"]:
		dir += Vector2.RIGHT
	# Como solo hay 4 direcciones, si hay dos activas priorizamos horizontal
	# (igual que hace tu player con _solo_cuatro_direcciones)
	if dir != Vector2.ZERO:
		if absf(dir.x) >= absf(dir.y):
			dir = Vector2(signf(dir.x), 0.0)
		else:
			dir = Vector2(0.0, signf(dir.y))
	Autoload.joystick_direction = dir
