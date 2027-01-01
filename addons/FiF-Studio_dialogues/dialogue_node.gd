@tool
extends GraphNode
# =============================================================================
# dialogue_node.gd
# Nodo visual de diálogo.
# - Hijo 0: VBox principal (key, texto, action)
# - Hijos 1..N: filas de opciones
# - Slot 0: entrada izq + salida next der
# - Slots 1..N: salida der por opción
# - Datos (key, text, action, options) son la VERDAD.
# - Silent setters para que el grafo no dispare señales.
# =============================================================================

@export var key: String = "nueva_key"
@export var text: String = ""
@export var action: String = ""
@export var options: Array = []
@export var is_start: bool = false

var _key_edit: LineEdit
var _text_edit: TextEdit
var _action_edit: LineEdit
var _start_btn: Button
var _vbox: VBoxContainer
var _silent: bool = false
var _ui_lista: bool = false
var _extra_fields: Dictionary = {}

signal key_changed(old_key, new_key)
signal next_changed(port, new_value)
signal options_changed
signal start_toggled(node, is_start)
signal node_changed


func _ready() -> void:
	title = key
	_construir_ui()
	_aplicar_estilo()


func _construir_ui() -> void:
	if _ui_lista:
		return
	_ui_lista = true

	_vbox = VBoxContainer.new()
	_vbox.add_theme_constant_override("separation", 6)
	_vbox.custom_minimum_size = Vector2(340, 0)
	add_child(_vbox)

	# --- Header: start + key ---
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 4)
	_vbox.add_child(header)

	_start_btn = Button.new()
	_start_btn.text = "★"
	_start_btn.toggle_mode = true
	_start_btn.button_pressed = is_start
	_start_btn.tooltip_text = "Marcar como inicio"
	_start_btn.custom_minimum_size = Vector2(28, 28)
	_start_btn.add_theme_font_size_override("font_size", 16)
	_start_btn.pressed.connect(_on_start_toggled)
	header.add_child(_start_btn)

	var key_lbl = Label.new()
	key_lbl.text = "Key:"
	key_lbl.add_theme_font_size_override("font_size", 13)
	header.add_child(key_lbl)

	_key_edit = LineEdit.new()
	_key_edit.text = key
	_key_edit.placeholder_text = "guardia_1"
	_key_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_key_edit.add_theme_font_size_override("font_size", 15)
	_key_edit.add_theme_color_override("font_color", Color(0.95, 0.85, 0.55))
	_key_edit.text_changed.connect(_on_key_changed)
	header.add_child(_key_edit)

	_vbox.add_child(_separador())

	# --- Texto ---
	_vbox.add_child(_etiqueta("💬 Texto"))
	_text_edit = TextEdit.new()
	_text_edit.text = text
	_text_edit.custom_minimum_size = Vector2(320, 90)
	_text_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_text_edit.add_theme_font_size_override("font_size", 14)
	_text_edit.add_theme_color_override("font_color", Color(0.92, 0.92, 0.95))
	_text_edit.add_theme_color_override("background_color", Color(0.12, 0.12, 0.15))
	_text_edit.text_changed.connect(_on_text_changed)
	_vbox.add_child(_text_edit)

	_vbox.add_child(_separador())

	# --- Action (next) ---
	_vbox.add_child(_etiqueta("⚡ Next (si no hay opciones)"))
	_action_edit = LineEdit.new()
	_action_edit.text = action
	_action_edit.placeholder_text = "END / BATALLA:guardia Pedro / key"
	_action_edit.add_theme_font_size_override("font_size", 14)
	_action_edit.add_theme_color_override("font_color", Color(0.95, 0.75, 0.55))
	_action_edit.text_changed.connect(_on_action_changed)
	_vbox.add_child(_action_edit)

	_vbox.add_child(_separador())

	# --- Opciones ---
	_vbox.add_child(_etiqueta("📋 Opciones"))

	var add_btn = Button.new()
	add_btn.text = "＋ Añadir opción"
	add_btn.add_theme_font_size_override("font_size", 14)
	add_btn.add_theme_color_override("font_color", Color(0.7, 0.95, 0.7))
	add_btn.pressed.connect(_on_add_option)
	_vbox.add_child(add_btn)

	_rebuild_options_ui()
	_rebuild_slots()


func _etiqueta(txt: String) -> Label:
	var l = Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", Color(0.7, 0.7, 0.8))
	return l


func _separador() -> ColorRect:
	var s = ColorRect.new()
	s.color = Color(0.35, 0.35, 0.4)
	s.custom_minimum_size = Vector2(0, 2)
	return s


func _aplicar_estilo() -> void:
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.14, 0.18, 0.98)
	sb.border_color = Color(0.55, 0.75, 0.55)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(12)
	add_theme_stylebox_override("panel", sb)


func _color_opcion(i: int) -> Color:
	return Color.from_hsv(float(i) / max(1, options.size()), 0.65, 1.0)


# --- Callbacks de UI ---
func _on_start_toggled() -> void:
	if _silent:
		return
	is_start = _start_btn.button_pressed
	emit_signal("start_toggled", self, is_start)
	emit_signal("node_changed")


func _on_key_changed(new_text: String) -> void:
	if _silent:
		return
	var old = key
	key = new_text
	title = key
	emit_signal("key_changed", old, key)
	emit_signal("node_changed")


func _on_text_changed() -> void:
	if _text_edit != null:
		text = _text_edit.text
		emit_signal("node_changed")


func _on_action_changed(new_text: String) -> void:
	if _silent:
		return
	action = new_text
	emit_signal("next_changed", 0, new_text)
	emit_signal("node_changed")


func _on_add_option() -> void:
	options.append({"text": "Opción " + str(options.size() + 1), "next": ""})
	_rebuild_options_ui()
	_rebuild_slots()
	emit_signal("options_changed")
	emit_signal("node_changed")


func _on_remove_option(i: int) -> void:
	if i < 0 or i >= options.size():
		return
	options.remove_at(i)
	_rebuild_options_ui()
	_rebuild_slots()
	emit_signal("options_changed")
	emit_signal("node_changed")


func _on_opt_text_changed(i: int, new_text: String) -> void:
	if i < 0 or i >= options.size():
		return
	options[i]["text"] = new_text
	emit_signal("options_changed")
	emit_signal("node_changed")


func _on_opt_next_changed(i: int, new_text: String) -> void:
	if _silent:
		return
	if i < 0 or i >= options.size():
		return
	options[i]["next"] = new_text
	emit_signal("next_changed", i + 1, new_text)
	emit_signal("node_changed")


# --- Rebuild UI de opciones ---
func _rebuild_options_ui() -> void:
	var hijos = get_children()
	for i in range(hijos.size() - 1, 0, -1):
		var c = hijos[i]
		if c != _vbox:
			remove_child(c)
			c.queue_free()

	for i in range(options.size()):
		add_child(_crear_fila_opcion(i))


func _crear_fila_opcion(i: int) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.custom_minimum_size = Vector2(320, 0)

	var num = Label.new()
	num.text = str(i + 1) + "."
	num.add_theme_font_size_override("font_size", 14)
	num.add_theme_color_override("font_color", _color_opcion(i))
	num.custom_minimum_size = Vector2(26, 0)
	row.add_child(num)

	var txt = LineEdit.new()
	txt.text = options[i].get("text", "")
	txt.placeholder_text = "Texto"
	txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt.add_theme_font_size_override("font_size", 14)
	txt.add_theme_color_override("font_color", _color_opcion(i))
	txt.text_changed.connect(func(nv): _on_opt_text_changed(i, nv))
	row.add_child(txt)

	var nxt = LineEdit.new()
	nxt.text = options[i].get("next", "")
	nxt.placeholder_text = "next"
	nxt.custom_minimum_size = Vector2(120, 0)
	nxt.add_theme_font_size_override("font_size", 13)
	nxt.add_theme_color_override("font_color", Color(0.8, 0.8, 0.95))
	nxt.text_changed.connect(func(nv): _on_opt_next_changed(i, nv))
	row.add_child(nxt)

	var del = Button.new()
	del.text = "✕"
	del.add_theme_font_size_override("font_size", 14)
	del.add_theme_color_override("font_color", Color(0.95, 0.4, 0.4))
	del.pressed.connect(func(): _on_remove_option(i))
	row.add_child(del)

	return row


# --- Slots ---
func _rebuild_slots() -> void:
	clear_all_slots()
	# Slot 0: input + next output.
	set_slot(0, true, 0, Color(0.85, 0.85, 0.9), true, 0, Color(0.85, 0.85, 0.9))
	# Slots 1..N: option outputs.
	for i in range(options.size()):
		set_slot(i + 1, false, 0, Color.WHITE, true, 0, _color_opcion(i))


# --- Silent setters (llamados por el grafo) ---
func set_key_silent(new_key: String) -> void:
	_silent = true
	key = new_key
	title = key
	if _key_edit != null:
		_key_edit.text = new_key
	_silent = false


func set_action_silent(new_action: String) -> void:
	_silent = true
	action = new_action
	if _action_edit != null:
		_action_edit.text = new_action
	_silent = false


func set_option_next_silent(i: int, new_next: String) -> void:
	if i < 0 or i >= options.size():
		return
	_silent = true
	options[i]["next"] = new_next
	_update_option_lineedit(i, 1, new_next)
	_silent = false


func set_start_silent(val: bool) -> void:
	_silent = true
	is_start = val
	if _start_btn != null:
		_start_btn.set_pressed_no_signal(val)
	_silent = false


func _update_option_lineedit(opt_idx: int, field_idx: int, new_value: String) -> void:
	var row = get_child(opt_idx + 1)
	if row == null:
		return
	var child_idx = field_idx + 1
	if row.get_child_count() > child_idx:
		var e = row.get_child(child_idx)
		if e is LineEdit:
			e.text = new_value


# --- Serialización ---
func get_entry() -> Dictionary:
	var entry := {
		"text": text,
		"pos": [int(position_offset.x), int(position_offset.y)]
	}
	if options.size() > 0:
		var opts: Array = []
		for o in options:
			opts.append({"text": o.get("text", ""), "next": o.get("next", "")})
		entry["options"] = opts
	else:
		var nx = action if action != "" else "END"
		entry["next"] = nx
	for k in _extra_fields.keys():
		if not entry.has(k):
			entry[k] = _extra_fields[k]
	return entry


func set_extra_fields(extra: Dictionary) -> void:
	_extra_fields = extra


# --- Port names ---
func get_output_port_name(port: int) -> String:
	if port == 0:
		return "next"
	if port - 1 < options.size():
		return options[port - 1].get("text", "opción")
	return ""


func get_output_port_color(port: int) -> Color:
	if port == 0:
		return Color(0.85, 0.85, 0.9)
	if port - 1 < options.size():
		return _color_opcion(port - 1)
	return Color.WHITE
