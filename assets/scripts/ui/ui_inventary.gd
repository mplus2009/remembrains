extends Control
# =============================================================================
# ui_inventary.gd
# Inventario. Funciona en batalla y en el juego normal.
#
# Navegación:
#   ui_left / ui_right  → cambiar de sección (objects, keys, heart, equipament)
#   ui_up / ui_down     → navegar objetos (en lista) o acciones (en acción)
#   ui_z / ui_accept    → seleccionar objeto / ejecutar acción
#   ui_speed            → volver atrás / cerrar
#
# Secciones: objects, keys, heart, equipament.
# Acciones:  use (USE), TIRAR, EQUIPAR, ATRAS.
#
# Señales:
#   cerrado
#   objeto_usado(key, effect)
#   objeto_tirado(key)
#   objeto_equipado(key, effect)
# =============================================================================

# --- Base de datos de objetos ---
# type: "objects", "keys", "heart", "equipament"
# effect: {"heal": N} o {"atk": N}
var ITEMS =_ITEMS.ITEMS

const SECCIONES = ["objects", "keys", "heart", "equipament"]
const ACCIONES = ["use", "TIRAR", "EQUIPAR", "ATRAS"]

signal cerrado
signal objeto_usado(key, effect)
signal objeto_tirado(key)
signal objeto_equipado(key, effect)

@onready var secciones: Control = $secciones
@onready var selector_seccion: ColorRect = $secciones/selector
@onready var selector_objeto: ColorRect = $contain_object/selector
@onready var selector_accion: ColorRect = $use_object/selector
@onready var contain_object_vbox: VBoxContainer = $contain_object/VBoxContainer
@onready var use_object_vbox: VBoxContainer = $use_object/VBoxContainer
@onready var img_name: Label = $image/VBoxContainer/name
@onready var img_sprite: Sprite2D = $image/VBoxContainer/Sprite2D
@onready var text_data: RichTextLabel = $data/text_data
@onready var money_level: RichTextLabel = $data_money_level/txt

var _seccion_actual: int = 0
var _objeto_actual: int = 0
var _accion_actual: int = 0
var _focus_mode: String = "list"  # "list" o "action"
var _objetos_en_seccion: Array = []
var _en_batalla: bool = false


func _ready() -> void:
	# Asegurar que inventary exista.
	if Autoload.inventary == null:
		Autoload.inventary = {}

	# Habilitar BBCode en los RichTextLabel.
	money_level.bbcode_enabled = true
	text_data.bbcode_enabled = true

	_en_batalla = Autoload.battle_in

	# Limpiar la fila de ejemplo del .tscn.
	for c in contain_object_vbox.get_children():
		c.queue_free()

	# Ocultar selector de acción hasta que se entre en modo acción.
	selector_accion.visible = false

	_refresh()


# -----------------------------------------------------------------------------
# Refresh general
# -----------------------------------------------------------------------------
func _refresh() -> void:
	_actualizar_seccion()
	_actualizar_lista_objetos()
	_actualizar_info()
	_actualizar_dinero_nivel()


# -----------------------------------------------------------------------------
# Sección (selector amarillo arriba)
# -----------------------------------------------------------------------------
func _actualizar_seccion() -> void:
	var sec_nodo = secciones.get_node_or_null(SECCIONES[_seccion_actual])
	if sec_nodo == null:
		return
	var cr = sec_nodo.get_node_or_null("ColorRect")
	if cr == null:
		return
	var sec_global = secciones.get_global_rect().position
	var cr_global = cr.get_global_rect()
	selector_seccion.position = cr_global.position - sec_global - Vector2(4, 4)
	selector_seccion.size = cr_global.size + Vector2(8, 8)


# -----------------------------------------------------------------------------
# Lista de objetos (filas dinámicas)
# -----------------------------------------------------------------------------
func _actualizar_lista_objetos() -> void:
	for c in contain_object_vbox.get_children():
		c.queue_free()

	var seccion = SECCIONES[_seccion_actual]
	_objetos_en_seccion = []
	for k in Autoload.inventary.keys():
		if not ITEMS.has(k):
			continue
		var tipo = ITEMS[k].get("type", "objects")
		if tipo == seccion and Autoload.inventary[k] > 0:
			_objetos_en_seccion.append(k)

	if _objeto_actual >= _objetos_en_seccion.size():
		_objeto_actual = max(0, _objetos_en_seccion.size() - 1)

	for i in range(_objetos_en_seccion.size()):
		var k = _objetos_en_seccion[i]
		var item = ITEMS[k]
		var cant = Autoload.inventary[k]
		var texto = item["name"] + "  x" + str(cant)
		contain_object_vbox.add_child(_crear_fila(texto))

	# Esperar un frame a que el layout se actualice y posicionar selector.
	await get_tree().process_frame
	_posicionar_selector_objeto()


func _crear_fila(texto: String) -> Control:
	var row = Control.new()
	row.custom_minimum_size = Vector2(0, 39)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var bg = ColorRect.new()
	bg.color = Color(0.29, 0.29, 0.29, 1)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.add_child(bg)

	var lbl = Label.new()
	lbl.text = texto
	lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 16)
	row.add_child(lbl)

	return row


func _posicionar_selector_objeto() -> void:
	if _objetos_en_seccion.size() == 0:
		selector_objeto.visible = false
		return
	selector_objeto.visible = true
	if _objeto_actual >= contain_object_vbox.get_child_count():
		return
	var row = contain_object_vbox.get_child(_objeto_actual)
	if row == null:
		return
	var cc_global = $contain_object.get_global_rect().position
	var row_global = row.get_global_rect()
	selector_objeto.position = row_global.position - cc_global - Vector2(3, 3)
	selector_objeto.size = row_global.size + Vector2(6, 6)


# -----------------------------------------------------------------------------
# Acción (selector amarillo derecha)
# -----------------------------------------------------------------------------
func _posicionar_selector_accion() -> void:
	var accion = ACCIONES[_accion_actual]
	var accion_nodo = use_object_vbox.get_node_or_null(accion)
	if accion_nodo == null:
		return
	var cr = accion_nodo.get_node_or_null("ColorRect")
	if cr == null:
		return
	var uo_global = $use_object.get_global_rect().position
	var cr_global = cr.get_global_rect()
	selector_accion.position = cr_global.position - uo_global - Vector2(4, 4)
	selector_accion.size = cr_global.size + Vector2(8, 8)


# -----------------------------------------------------------------------------
# Info del objeto seleccionado
# -----------------------------------------------------------------------------
func _actualizar_info() -> void:
	if _objetos_en_seccion.size() == 0 or _objeto_actual >= _objetos_en_seccion.size():
		img_name.text = "(vacío)"
		text_data.text = ""
		img_sprite.texture = null
		return
	var k = _objetos_en_seccion[_objeto_actual]
	var item = ITEMS[k]
	img_name.text = item["name"]
	text_data.text = item.get("description", "")
	if item.has("sprite"):
		var tex = load(item["sprite"])
		img_sprite.texture = tex if tex != null else null
	else:
		img_sprite.texture = null


func _actualizar_dinero_nivel() -> void:
	money_level.text = "[color=yellow]Dinero:[/color] [b]%d[/b]\n[color=cyan]Nivel:[/color] [b]%d[/b]\n[color=green]Exp:[/color] [b]%d / %d[/b]" % [
		Battles.dinero, Battles.nivel, Battles.experiencia, Battles.exp_siguiente_nivel
	]


# -----------------------------------------------------------------------------
# Input
# -----------------------------------------------------------------------------
func _physics_process(_delta: float) -> void:
	if _focus_mode == "list":
		_input_lista()
	else:
		_input_accion()


func _input_lista() -> void:
	if Input.is_action_just_pressed('ui_left'):
		_seccion_actual = (_seccion_actual - 1 + SECCIONES.size()) % SECCIONES.size()
		_objeto_actual = 0
		_refresh()
	elif Input.is_action_just_pressed('ui_right'):
		_seccion_actual = (_seccion_actual + 1) % SECCIONES.size()
		_objeto_actual = 0
		_refresh()
	elif Input.is_action_just_pressed('ui_up'):
		if _objetos_en_seccion.size() > 0:
			_objeto_actual = (_objeto_actual - 1 + _objetos_en_seccion.size()) % _objetos_en_seccion.size()
			_posicionar_selector_objeto()
			_actualizar_info()
	elif Input.is_action_just_pressed('ui_down'):
		if _objetos_en_seccion.size() > 0:
			_objeto_actual = (_objeto_actual + 1) % _objetos_en_seccion.size()
			_posicionar_selector_objeto()
			_actualizar_info()
	elif Input.is_action_just_pressed('ui_z') or Input.is_action_just_pressed('ui_accept'):
		if _objetos_en_seccion.size() > 0:
			_focus_mode = "action"
			_accion_actual = 0
			selector_accion.visible = true
			_posicionar_selector_accion()
	elif Input.is_action_just_pressed('ui_speed'):
		_cerrar()


func _input_accion() -> void:
	if Input.is_action_just_pressed('ui_up'):
		_accion_actual = (_accion_actual - 1 + ACCIONES.size()) % ACCIONES.size()
		_posicionar_selector_accion()
	elif Input.is_action_just_pressed('ui_down'):
		_accion_actual = (_accion_actual + 1) % ACCIONES.size()
		_posicionar_selector_accion()
	elif Input.is_action_just_pressed('ui_z') or Input.is_action_just_pressed('ui_accept'):
		_ejecutar_accion()
	elif Input.is_action_just_pressed('ui_speed'):
		_focus_mode = "list"
		selector_accion.visible = false
		_posicionar_selector_objeto()


# -----------------------------------------------------------------------------
# Acciones
# -----------------------------------------------------------------------------
func _ejecutar_accion() -> void:
	if _objetos_en_seccion.size() == 0 or _objeto_actual >= _objetos_en_seccion.size():
		return
	var k = _objetos_en_seccion[_objeto_actual]
	var item = ITEMS[k]
	var accion = ACCIONES[_accion_actual]
	match accion:
		"use":
			_usar_objeto(k, item)
		"TIRAR":
			_tirar_objeto(k)
		"EQUIPAR":
			_equipar_objeto(k, item)
		"ATRAS":
			_focus_mode = "list"
			selector_accion.visible = false
			_posicionar_selector_objeto()


func _usar_objeto(k: String, item: Dictionary) -> void:
	if not item.has("effect"):
		return
	var eff = item["effect"]
	if eff.has("heal"):
		Battles.player_ps = min(Battles.player_ps_max, Battles.player_ps + eff["heal"])
		_quitar_uno(k)
		emit_signal("objeto_usado", k, eff)
		_focus_mode = "list"
		selector_accion.visible = false
		_refresh()


func _tirar_objeto(k: String) -> void:
	_quitar_uno(k)
	emit_signal("objeto_tirado", k)
	_focus_mode = "list"
	selector_accion.visible = false
	_refresh()


func _equipar_objeto(k: String, item: Dictionary) -> void:
	if not item.has("effect"):
		return
	var eff = item["effect"]
	if eff.has("atk"):
		Battles.player_danno_b = eff["atk"]
		Battles.player_danno_m = eff["atk"] * 2
		Battles.player_danno_a = eff["atk"] * 3
		Battles.player_danno_c = eff["atk"] * 4
		emit_signal("objeto_equipado", k, eff)
		_cerrar()


func _quitar_uno(k: String) -> void:
	if not Autoload.inventary.has(k):
		return
	Autoload.inventary[k] -= 1
	if Autoload.inventary[k] <= 0:
		Autoload.inventary.erase(k)


func _cerrar() -> void:
	emit_signal("cerrado")
	hide()


# -----------------------------------------------------------------------------
# API pública
# -----------------------------------------------------------------------------
func abrir() -> void:
	_en_batalla = Autoload.battle_in
	_seccion_actual = 0
	_objeto_actual = 0
	_accion_actual = 0
	_focus_mode = "list"
	selector_accion.visible = false
	show()
	_refresh()


func agregar_item(k: String, cant: int = 1) -> void:
	if not Autoload.inventary.has(k):
		Autoload.inventary[k] = 0
	Autoload.inventary[k] += cant
	if visible:
		_refresh()
