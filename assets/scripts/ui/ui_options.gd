extends Control
# =============================================================================
# ui_options.gd
# Menú de pausa/opciones con 4 opciones en grid 2x2:
#   atras   | save
#   settings| inventary
#
# Navegación:
#   ui_left / ui_right  → cambiar columna (izquierda/derecha)
#   ui_up / ui_down     → cambiar fila (arriba/abajo)
#   ui_z / ui_accept    → ejecutar opción
#   ui_speed            → cerrar (igual que "atras")
#
# Pausa el juego al abrirse (get_tree().paused = true).
#
# Señales:
#   cerrado
#   save_solicitado
#   settings_solicitado
# =============================================================================

signal cerrado
signal save_solicitado
signal settings_solicitado

@onready var selector: ColorRect = $selector
@onready var opt_atras: Control = $atras
@onready var opt_save: Control = $save
@onready var opt_settings: Control = $settings
@onready var opt_inventary: Control = $inventary

var _opciones: Array = []
var _opcion_actual: int = 0
var _inventario_abierto: bool = false
var _inventario: Control = null
var _prev_player_moved: bool = true

const ORDEN = ["atras", "save", "settings", "inventary"]
const RUTA_INVENTARIO = "res://assets/senes/UI/ui_inventary.tscn"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_opciones = [opt_atras, opt_save, opt_settings, opt_inventary]
	_opcion_actual = 0
	hide()


func _physics_process(_delta: float) -> void:
	if _inventario_abierto:
		return
	if Input.is_action_just_pressed('ui_left'):
		_mover_izquierda()
	elif Input.is_action_just_pressed('ui_right'):
		_mover_derecha()
	elif Input.is_action_just_pressed('ui_up'):
		_mover_arriba()
	elif Input.is_action_just_pressed('ui_down'):
		_mover_abajo()
	elif Input.is_action_just_pressed('ui_z') or Input.is_action_just_pressed('ui_accept'):
		_ejecutar()
	elif Input.is_action_just_pressed('ui_speed'):
		_cerrar()


# -----------------------------------------------------------------------------
# Navegación en grid 2x2
# -----------------------------------------------------------------------------
func _mover_izquierda() -> void:
	_opcion_actual = (_opcion_actual / 2) * 2
	_posicionar_selector()


func _mover_derecha() -> void:
	_opcion_actual = (_opcion_actual / 2) * 2 + 1
	_posicionar_selector()


func _mover_arriba() -> void:
	_opcion_actual = _opcion_actual % 2
	_posicionar_selector()


func _mover_abajo() -> void:
	_opcion_actual = _opcion_actual % 2 + 2
	_posicionar_selector()


# -----------------------------------------------------------------------------
# Selector
# -----------------------------------------------------------------------------
func _posicionar_selector() -> void:
	if _opcion_actual < 0 or _opcion_actual >= _opciones.size():
		return
	var opt = _opciones[_opcion_actual]
	if opt == null:
		return
	var cr = opt.get_node_or_null("ColorRect")
	if cr == null:
		return
	var cr_rect = cr.get_global_rect()
	var base_rect = get_global_rect()
	selector.position = cr_rect.position - base_rect.position
	selector.size = cr_rect.size


# -----------------------------------------------------------------------------
# Acciones
# -----------------------------------------------------------------------------
func _ejecutar() -> void:
	match ORDEN[_opcion_actual]:
		"atras":
			_cerrar()
		"save":
			print("[ui_options] SAVE solicitado")
			emit_signal("save_solicitado")
		"settings":
			print("[ui_options] SETTINGS solicitado")
			emit_signal("settings_solicitado")
		"inventary":
			_abrir_inventario()


func _cerrar() -> void:
	_reanudar()
	emit_signal("cerrado")
	hide()


func _abrir_inventario() -> void:
	if _inventario_abierto:
		return
	if not ResourceLoader.exists(RUTA_INVENTARIO):
		push_error("[ui_options] No existe: " + RUTA_INVENTARIO)
		return
	var esc = load(RUTA_INVENTARIO)
	if esc == null:
		return
	_inventario = esc.instantiate()
	_inventario.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_inventario)
	_inventario.abrir()
	_inventario_abierto = true
	if _inventario.has_signal("cerrado"):
		_inventario.cerrado.connect(_on_inventario_cerrado)


func _on_inventario_cerrado() -> void:
	if _inventario != null:
		_inventario.queue_free()
		_inventario = null
	await get_tree().process_frame
	_inventario_abierto = false
	_posicionar_selector()


# -----------------------------------------------------------------------------
# Pausa
# -----------------------------------------------------------------------------
func _pausar() -> void:
	_prev_player_moved = Autoload.player_moved
	get_tree().paused = true
	Autoload.player_moved = false


func _reanudar() -> void:
	get_tree().paused = false
	Autoload.player_moved = _prev_player_moved


# -----------------------------------------------------------------------------
# API pública
# -----------------------------------------------------------------------------
func abrir() -> void:
	_opcion_actual = 0
	show()
	_posicionar_selector()
	_pausar()
