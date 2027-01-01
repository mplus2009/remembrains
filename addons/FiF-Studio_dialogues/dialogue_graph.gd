@tool
extends Control
# =============================================================================
# dialogue_graph.gd
# Editor visual de diálogos. Toolbar + GraphEdit + serialización + validación.
# =============================================================================

const RUTA_NODO := "res://addons/FiF-Studio_dialogues/dialogue_node.tscn"
const RUTA_DEFECTO := "res://assets/lang/dialogues_es.json"
const PREFIJO_META := "_"

var _graph: GraphEdit
var _toolbar: HBoxContainer
var _status: Label
var _file_dialog: FileDialog
var _file_dialog_mode: String = ""
var _preview_window: Window
var _preview_label: Label
var _preview_buttons: HBoxContainer

var _ultima_ruta: String = RUTA_DEFECTO
var _start_key: String = ""
var _nodo_start: GraphNode = null
var _meta_fields: Dictionary = {}


func _ready() -> void:
	_build_ui()
	_connect_signals()


# -----------------------------------------------------------------------------
# UI
# -----------------------------------------------------------------------------
func _build_ui() -> void:
	var root = VBoxContainer.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 0)

	_toolbar = HBoxContainer.new()
	_toolbar.add_theme_constant_override("separation", 6)
	_toolbar.custom_minimum_size = Vector2(0, 42)
	root.add_child(_toolbar)

	_toolbar.add_child(_btn("Nuevo", _on_new, KEY_N, true, true, "Ctrl+Shift+N"))
	_toolbar.add_child(_btn("Abrir", _on_open, KEY_O, true, false, "Ctrl+O"))
	_toolbar.add_child(_btn("Guardar", _on_save, KEY_S, true, false, "Ctrl+S"))
	_toolbar.add_child(_btn("Exportar", _on_export, KEY_E, true, false, "Ctrl+E"))
	_toolbar.add_child(_btn("Importar", _on_import, KEY_I, true, false, "Ctrl+I"))
	_toolbar.add_child(VSeparator.new())
	_toolbar.add_child(_btn("+ Nodo", _on_add_node, KEY_N, true, false, "Ctrl+N"))
	_toolbar.add_child(_btn("Auto-layout", _on_auto_layout, KEY_L, true, false, "Ctrl+L"))
	_toolbar.add_child(_btn("Previsualizar", _on_preview, KEY_P, true, false, "Ctrl+P"))
	_toolbar.add_child(_btn("Buscar", _on_search, KEY_F, true, false, "Ctrl+F"))

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_toolbar.add_child(spacer)

	_status = Label.new()
	_status.text = "Listo"
	_status.add_theme_font_size_override("font_size", 12)
	_status.add_theme_color_override("font_color", Color(0.6, 0.85, 0.6))
	_toolbar.add_child(_status)

	_graph = GraphEdit.new()
	_graph.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_graph.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_graph.custom_minimum_size = Vector2(400, 300)
	_graph.right_disconnects = true
	_graph.show_grid = true
	_graph.snapping_enabled = true
	_graph.snapping_distance = 20
	_graph.minimap_enabled = true
	_graph.minimap_size = Vector2(180, 110)
	_graph.connection_lines_curvature = 0.5
	_graph.connection_lines_thickness = 3.0
	_graph.zoom_min = 0.3
	_graph.zoom_max = 2.5
	root.add_child(_graph)

	_file_dialog = FileDialog.new()
	_file_dialog.access = FileDialog.ACCESS_RESOURCES
	_file_dialog.use_native_dialog = false
	_file_dialog.size = Vector2(700, 500)
	_file_dialog.filters = PackedStringArray(["*.json ; Archivos JSON"])
	add_child(_file_dialog)
	_file_dialog.file_selected.connect(_on_file_selected)
	_file_dialog.canceled.connect(_on_file_canceled)


func _btn(txt: String, cb: Callable, keycode: int, ctrl: bool, shift: bool, tooltip: String) -> Button:
	var b = Button.new()
	b.text = txt
	b.tooltip_text = tooltip
	b.add_theme_font_size_override("font_size", 13)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	if keycode != 0:
		var ev = InputEventKey.new()
		ev.keycode = keycode
		ev.ctrl_pressed = ctrl
		ev.shift_pressed = shift
		var sc = Shortcut.new()
		sc.events = [ev]
		b.shortcut = sc
	return b


func _connect_signals() -> void:
	_graph.connection_request.connect(_on_connection_request)
	_graph.connection_to_empty.connect(_on_connection_to_empty)
	_graph.disconnection_request.connect(_on_disconnection_request)
	_graph.delete_nodes_request.connect(_on_delete_nodes)


# -----------------------------------------------------------------------------
# Helpers
# -----------------------------------------------------------------------------
func _existe_key(k: String) -> bool:
	for c in _graph.get_children():
		if c is GraphNode and "key" in c and c.key == k:
			return true
	return false


func _find_node_by_key(k: String) -> GraphNode:
	for c in _graph.get_children():
		if c is GraphNode and "key" in c and c.key == k:
			return c
	return null


func _generar_key_unica(base: String) -> String:
	if base == "":
		base = "nodo"
	var n = 1
	var k = base + "_" + str(n)
	while _existe_key(k):
		n += 1
		k = base + "_" + str(n)
	return k


func _pos_mouse_en_grafo() -> Vector2:
	var mouse_local = _graph.get_local_mouse_position()
	var zoom = _graph.zoom
	var scroll = _graph.scroll_offset
	return scroll + mouse_local / zoom


# -----------------------------------------------------------------------------
# Nodos
# -----------------------------------------------------------------------------
func _crear_nodo(k: String, txt: String, act: String, opts: Array, pos: Vector2, extra: Dictionary = {}) -> GraphNode:
	if not ResourceLoader.exists(RUTA_NODO):
		push_error("[FiF] No existe: " + RUTA_NODO)
		return null
	var esc = load(RUTA_NODO)
	if esc == null:
		push_error("[FiF] No se pudo cargar nodo")
		return null
	var nodo = esc.instantiate()
	if nodo == null:
		return null

	nodo.key = k
	nodo.text = txt
	nodo.action = act
	nodo.options = opts
	nodo._extra_fields = extra

	_graph.add_child(nodo)
	nodo.name = k
	# Posición DESPUÉS de add_child para que _ready() no la resetee.
	nodo.position_offset = pos

	if nodo.has_signal("key_changed"):
		nodo.key_changed.connect(_on_node_key_changed.bind(nodo))
	if nodo.has_signal("next_changed"):
		nodo.next_changed.connect(_on_node_next_changed.bind(nodo))
	if nodo.has_signal("options_changed"):
		nodo.options_changed.connect(_on_node_options_changed.bind(nodo))
	if nodo.has_signal("start_toggled"):
		nodo.start_toggled.connect(_on_node_start_toggled)

	return nodo


func _on_add_node() -> void:
	var key = _generar_key_unica("nodo")
	var pos = _pos_mouse_en_grafo() - Vector2(170, 60)
	var nodo = _crear_nodo(key, "Nuevo diálogo", "", [], pos)
	if nodo == null:
		_status.text = "Error al crear nodo"
		return
	_status.text = "Nodo creado: " + key


func _on_delete_nodes(nodes: Array) -> void:
	for n in nodes:
		var nodo = _graph.get_node_or_null(NodePath(str(n)))
		if nodo == null:
			continue
		for c in _graph.get_connection_list():
			if c["from_node"] == n or c["to_node"] == n:
				_graph.disconnect_node(c["from_node"], c["from_port"], c["to_node"], c["to_port"])
		if nodo == _nodo_start:
			_nodo_start = null
			_start_key = ""
		_graph.remove_child(nodo)
		nodo.queue_free()
	_status.text = "Nodos eliminados"


# -----------------------------------------------------------------------------
# Conexiones
# -----------------------------------------------------------------------------
func _on_connection_request(fn: StringName, fp: int, tn: StringName, tp: int) -> void:
	if fn == tn:
		_status.text = "No puedes conectar un nodo consigo mismo"
		return
	for c in _graph.get_connection_list():
		if c["from_node"] == fn and c["from_port"] == fp \
			and c["to_node"] == tn and c["to_port"] == tp:
			return
	if _crearia_ciclo(fn, tn):
		_status.text = "No se puede conectar: crearía un ciclo"
		return

	_graph.connect_node(fn, fp, tn, tp)

	var from_node = _graph.get_node_or_null(NodePath(str(fn)))
	var to_node = _graph.get_node_or_null(NodePath(str(tn)))
	if from_node != null and to_node != null and "key" in to_node:
		var dest_key = to_node.key
		if fp == 0:
			if from_node.has_method("set_action_silent"):
				from_node.set_action_silent(dest_key)
		else:
			if from_node.has_method("set_option_next_silent"):
				from_node.set_option_next_silent(fp - 1, dest_key)
	_status.text = "Conexión creada"


func _on_connection_to_empty(fn: StringName, fp: int, rel_pos: Vector2) -> void:
	var source = _graph.get_node_or_null(NodePath(str(fn)))
	if source == null or not "key" in source:
		return

	var new_key = _generar_key_unica(source.key)
	var new_node = _crear_nodo(new_key, "", "", [], rel_pos)
	if new_node == null:
		return

	_graph.connect_node(fn, fp, new_node.name, 0)

	if fp == 0:
		if source.has_method("set_action_silent"):
			source.set_action_silent(new_key)
	else:
		if source.has_method("set_option_next_silent"):
			source.set_option_next_silent(fp - 1, new_key)
	_status.text = "Nodo creado y conectado: " + new_key


func _on_disconnection_request(fn: StringName, fp: int, tn: StringName, tp: int) -> void:
	_graph.disconnect_node(fn, fp, tn, tp)
	var from_node = _graph.get_node_or_null(NodePath(str(fn)))
	if from_node != null:
		if fp == 0:
			if from_node.has_method("set_action_silent"):
				from_node.set_action_silent("")
		else:
			if from_node.has_method("set_option_next_silent"):
				from_node.set_option_next_silent(fp - 1, "")
	_status.text = "Conexión eliminada"


func _crearia_ciclo(fn: StringName, tn: StringName) -> bool:
	return _hay_camino(tn, fn)


func _hay_camino(origen: StringName, destino: StringName) -> bool:
	if origen == destino:
		return true
	for c in _graph.get_connection_list():
		if c["from_node"] == origen:
			if _hay_camino(c["to_node"], destino):
				return true
	return false


# -----------------------------------------------------------------------------
# Señales de nodo
# -----------------------------------------------------------------------------
func _on_node_key_changed(old_key: String, new_key: String, nodo: GraphNode) -> void:
	if new_key == "":
		_status.text = "Key vacía no permitida"
		nodo.set_key_silent(old_key)
		return
	if new_key.begins_with(PREFIJO_META):
		_status.text = "Key no puede empezar con _"
		nodo.set_key_silent(old_key)
		return
	for c in _graph.get_children():
		if c is GraphNode and "key" in c and c != nodo and c.key == new_key:
			_status.text = "Key duplicada: " + new_key
			nodo.set_key_silent(old_key)
			return

	for c in _graph.get_children():
		if not c is GraphNode or not "key" in c or c == nodo:
			continue
		if c.action == old_key and c.has_method("set_action_silent"):
			c.set_action_silent(new_key)
		if "options" in c:
			for i in range(c.options.size()):
				if c.options[i].get("next", "") == old_key and c.has_method("set_option_next_silent"):
					c.set_option_next_silent(i, new_key)

	# Renombrar el nodo visualmente
	nodo.name = new_key

	if _start_key == old_key:
		_start_key = new_key
	_status.text = "Key: " + old_key + " → " + new_key


func _on_node_next_changed(port: int, new_value: String, nodo: GraphNode) -> void:
	for c in _graph.get_connection_list():
		if c["from_node"] == nodo.name and c["from_port"] == port:
			_graph.disconnect_node(c["from_node"], c["from_port"], c["to_node"], c["to_port"])
			break
	if new_value == "" or new_value == "END":
		return
	if new_value.contains(":"):
		return
	var dest = _find_node_by_key(new_value)
	if dest != null and dest != nodo:
		_graph.connect_node(nodo.name, port, dest.name, 0)
		_status.text = "Conexión visual: " + new_value


func _on_node_options_changed(_nodo: GraphNode) -> void:
	_validar_conexiones()


func _validar_conexiones() -> void:
	for c in _graph.get_connection_list():
		var f = _graph.get_node_or_null(NodePath(c["from_node"]))
		var t = _graph.get_node_or_null(NodePath(c["to_node"]))
		if f == null or t == null:
			_graph.disconnect_node(c["from_node"], c["from_port"], c["to_node"], c["to_port"])
			continue
		var max_port = 1
		if "options" in f:
			max_port += f.options.size()
		if c["from_port"] >= max_port:
			_graph.disconnect_node(c["from_node"], c["from_port"], c["to_node"], c["to_port"])


func _on_node_start_toggled(nodo: GraphNode, is_start: bool) -> void:
	if is_start:
		if _nodo_start != null and _nodo_start != nodo:
			if _nodo_start.has_method("set_start_silent"):
				_nodo_start.set_start_silent(false)
		_nodo_start = nodo
		_start_key = nodo.key
	else:
		if _nodo_start == nodo:
			_nodo_start = null
			_start_key = ""


# -----------------------------------------------------------------------------
# Serialización
# -----------------------------------------------------------------------------
func _serialize() -> Dictionary:
	var data: Dictionary = {}
	for c in _graph.get_children():
		if not c is GraphNode:
			continue
		if not "key" in c:
			continue
		if c.key == "" or c.key.begins_with(PREFIJO_META):
			continue
		if data.has(c.key):
			push_warning("[FiF] Key duplicada: " + c.key)
			continue
		data[c.key] = c.get_entry()
	if _start_key != "":
		data["_start"] = _start_key
	for k in _meta_fields.keys():
		if k != "_start":
			data[k] = _meta_fields[k]
	return data


func _deserialize(data) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		push_error("[FiF] JSON no es diccionario")
		return false

	_on_new()

	var start_key = ""
	if data.has("_start") and data["_start"] is String:
		start_key = data["_start"]

	_meta_fields = {}
	for k in data.keys():
		if k.begins_with(PREFIJO_META) and k != "_start":
			_meta_fields[k] = data[k]

	var keys: Array = []
	for k in data.keys():
		if k.begins_with(PREFIJO_META):
			continue
		if not data[k] is Dictionary:
			continue
		keys.append(k)

	var key_to_node: Dictionary = {}
	var key_to_pos: Dictionary = {}
	var idx = 0
	for k in keys:
		var entry = data[k]
		var txt = entry.get("text", "")
		var act = ""
		var opts: Array = []
		if entry.has("options") and entry["options"] is Array:
			for o in entry["options"]:
				if o is Dictionary:
					opts.append({"text": o.get("text", ""), "next": o.get("next", "")})
		else:
			act = entry.get("next", "")
		var pos = Vector2(100 + (idx % 5) * 400, 100 + (idx / 5) * 340)
		if entry.has("pos") and entry["pos"] is Array and entry["pos"].size() >= 2:
			pos = Vector2(float(entry["pos"][0]), float(entry["pos"][1]))
		key_to_pos[k] = pos

		var extra = {}
		for ek in entry.keys():
			if not ek in ["text", "next", "options", "pos"]:
				extra[ek] = entry[ek]

		var nodo = _crear_nodo(k, txt, act, opts, Vector2.ZERO, extra)
		if nodo != null:
			key_to_node[k] = nodo
		idx += 1

	# Esperar 2 frames: _ready() y layout de la UI.
	await get_tree().process_frame
	await get_tree().process_frame

	# SEGUNDO PASE: fijar posiciones después de _ready().
	for k in keys:
		var nodo = key_to_node.get(k)
		if nodo != null and key_to_pos.has(k):
			nodo.position_offset = key_to_pos[k]

	await get_tree().process_frame

	for k in keys:
		var entry = data[k]
		var nodo = key_to_node.get(k)
		if nodo == null:
			continue
		if entry.has("options") and entry["options"] is Array:
			for i in range(entry["options"].size()):
				var o = entry["options"][i]
				var nx = o.get("next", "")
				if nx != "" and nx != "END" and not nx.contains(":") and key_to_node.has(nx):
					_graph.connect_node(nodo.name, i + 1, key_to_node[nx].name, 0)
		else:
			var nx = entry.get("next", "")
			if nx != "" and nx != "END" and not nx.contains(":") and key_to_node.has(nx):
				_graph.connect_node(nodo.name, 0, key_to_node[nx].name, 0)

	if start_key != "" and key_to_node.has(start_key):
		var start_node = key_to_node[start_key]
		if start_node.has_method("set_start_silent"):
			start_node.set_start_silent(true)
		_nodo_start = start_node
		_start_key = start_key

	_status.text = "Cargado: %d nodos" % keys.size()
	return true


# -----------------------------------------------------------------------------
# Archivos
# -----------------------------------------------------------------------------
func _on_new() -> void:
	_graph.clear_connections()
	for c in _graph.get_children():
		if c is GraphNode:
			_graph.remove_child(c)
			c.queue_free()
	_start_key = ""
	_nodo_start = null
	_meta_fields = {}
	_status.text = "Grafo vacío"


func _on_open() -> void:
	_file_dialog_mode = "open"
	_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_file_dialog.title = "Abrir JSON"
	_file_dialog.current_path = _ultima_ruta
	_file_dialog.popup_centered()


func _on_save() -> void:
	if _ultima_ruta == "":
		_on_export()
		return
	_guardar_a(_ultima_ruta)


func _on_export() -> void:
	_file_dialog_mode = "export"
	_file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	_file_dialog.title = "Exportar JSON"
	_file_dialog.current_path = _ultima_ruta
	_file_dialog.popup_centered()


func _on_import() -> void:
	_file_dialog_mode = "import"
	_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_file_dialog.title = "Importar JSON"
	_file_dialog.current_path = _ultima_ruta
	_file_dialog.popup_centered()


func _guardar_a(path: String) -> bool:
	var data = _serialize()
	print("[FiF] Guardando a: ", path, " con ", data.size(), " entradas")
	var errores = _validar(data)
	if errores.size() > 0:
		_status.text = "Avisos: " + str(errores.size())
		for e in errores:
			push_warning("[FiF] " + e)
	var f = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		var err = FileAccess.get_open_error()
		_status.text = "Error al escribir: " + path.get_file()
		push_error("[FiF] No se pudo escribir: " + path + " (error " + str(err) + ")")
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.flush()
	f.close()
	_ultima_ruta = path
	_status.text = "Guardado: " + path.get_file()
	print("[FiF] Exportado OK: ", path)
	return true


func _cargar_de(path: String) -> bool:
	if not FileAccess.file_exists(path):
		_status.text = "Archivo no existe"
		return false
	var f = FileAccess.open(path, FileAccess.READ)
	if f == null:
		_status.text = "Error al leer"
		return false
	var txt = f.get_as_text()
	f.close()
	var data = JSON.parse_string(txt)
	if data == null:
		_status.text = "JSON inválido"
		push_error("[FiF] JSON inválido: " + path)
		return false
	var ok = await _deserialize(data)
	if ok:
		_ultima_ruta = path
	return ok


func _on_file_selected(path: String) -> void:
	match _file_dialog_mode:
		"open", "import":
			_cargar_de(path)
		"export":
			_guardar_a(path)
	_file_dialog_mode = ""


func _on_file_canceled() -> void:
	_file_dialog_mode = ""
	_status.text = "Cancelado"


# -----------------------------------------------------------------------------
# Validación
# -----------------------------------------------------------------------------
func _validar(data: Dictionary) -> Array:
	var errores: Array = []
	var keys: Array = []
	for k in data.keys():
		if k.begins_with(PREFIJO_META):
			continue
		keys.append(k)
	if keys.size() == 0:
		errores.append("No hay nodos")
		return errores

	for k in keys:
		var entry = data[k]
		if entry.has("options") and entry["options"] is Array and entry["options"].size() > 0 and entry.has("next"):
			errores.append(k + ": tiene options y next (se usará options)")
		if entry.has("next"):
			var nx = entry["next"]
			if nx != "" and nx != "END" and not nx.contains(":"):
				if not nx in keys:
					errores.append(k + ": next apunta a key inexistente: " + nx)
		if entry.has("options") and entry["options"] is Array:
			for i in range(entry["options"].size()):
				var onx = entry["options"][i].get("next", "")
				if onx != "" and onx != "END" and not onx.contains(":"):
					if not onx in keys:
						errores.append(k + " opción " + str(i+1) + ": next apunta a key inexistente: " + onx)
	return errores


# -----------------------------------------------------------------------------
# Auto-layout
# -----------------------------------------------------------------------------
func _on_auto_layout() -> void:
	var nodes: Array = []
	for c in _graph.get_children():
		if c is GraphNode and "key" in c:
			nodes.append(c)
	if nodes.size() == 0:
		return

	var children: Dictionary = {}
	var has_parent: Dictionary = {}
	for n in nodes:
		children[n.name] = []
		has_parent[n.name] = false

	for c in _graph.get_connection_list():
		if children.has(c["from_node"]):
			children[c["from_node"]].append(c["to_node"])
		has_parent[c["to_node"]] = true

	var roots: Array = []
	for n in nodes:
		if not has_parent.get(n.name, false):
			roots.append(n)
	if roots.is_empty():
		roots.append(nodes[0])

	var visited: Dictionary = {}
	var columns: Dictionary = {}
	for r in roots:
		_dfs_depth(r.name, 0, children, visited, columns)

	var x_step = 420
	var y_step = 380
	for depth in columns.keys():
		var col: Array = columns[depth]
		var start_x = 500 - (col.size() - 1) * x_step / 2
		for i in range(col.size()):
			var nodo = _graph.get_node_or_null(NodePath(str(col[i])))
			if nodo != null:
				nodo.position_offset = Vector2(start_x + i * x_step, 100 + depth * y_step)

	_status.text = "Auto-layout aplicado"


func _dfs_depth(n: StringName, depth: int, children: Dictionary, visited: Dictionary, columns: Dictionary) -> void:
	if visited.has(n):
		return
	visited[n] = depth
	if not columns.has(depth):
		columns[depth] = []
	columns[depth].append(n)
	for ch in children.get(n, []):
		_dfs_depth(ch, depth + 1, children, visited, columns)


# -----------------------------------------------------------------------------
# Previsualización
# -----------------------------------------------------------------------------
func _on_preview() -> void:
	var hay_nodos = false
	for c in _graph.get_children():
		if c is GraphNode and "key" in c:
			hay_nodos = true
			break
	if not hay_nodos:
		_status.text = "No hay nodos"
		return

	var start = _start_key
	if start == "" or _find_node_by_key(start) == null:
		for c in _graph.get_children():
			if c is GraphNode and "key" in c:
				start = c.key
				break

	if start == "":
		return
	_mostrar_preview(start)


func _mostrar_preview(start_key: String) -> void:
	if _preview_window != null and is_instance_valid(_preview_window):
		_preview_window.queue_free()

	_preview_window = Window.new()
	_preview_window.title = "Previsualización"
	_preview_window.size = Vector2i(560, 400)
	_preview_window.transient = true

	var vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_preview_window.add_child(vbox)

	_preview_label = Label.new()
	_preview_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_label.add_theme_font_size_override("font_size", 16)
	_preview_label.custom_minimum_size = Vector2(0, 120)
	vbox.add_child(_preview_label)

	_preview_buttons = HBoxContainer.new()
	_preview_buttons.add_theme_constant_override("separation", 8)
	vbox.add_child(_preview_buttons)

	add_child(_preview_window)
	_preview_window.popup_centered()
	_actualizar_preview(start_key)


func _actualizar_preview(key: String) -> void:
	for c in _preview_buttons.get_children():
		c.queue_free()

	var nodo = _find_node_by_key(key)
	if nodo == null:
		_preview_label.text = "--- FIN ---"
		return

	_preview_label.text = nodo.text if nodo.text != "" else "(vacío)"

	if nodo.options.size() > 0:
		for i in range(nodo.options.size()):
			var opt = nodo.options[i]
			var b = Button.new()
			b.text = opt.get("text", "Opción " + str(i+1))
			var dest = opt.get("next", "")
			b.pressed.connect(func(): _preview_ir_a(dest))
			_preview_buttons.add_child(b)
	else:
		var b = Button.new()
		b.text = "Continuar ▶"
		b.pressed.connect(func(): _preview_ir_a(nodo.action))
		_preview_buttons.add_child(b)


func _preview_ir_a(destino: String) -> void:
	if destino == "" or destino == "END":
		_preview_label.text = "--- FIN ---"
		for c in _preview_buttons.get_children():
			c.queue_free()
		return
	if destino.begins_with("BATALLA:"):
		var enemigo = destino.split(":")[1]
		_preview_label.text = "⚔ BATALLA contra: " + enemigo
		for c in _preview_buttons.get_children():
			c.queue_free()
		return
	_actualizar_preview(destino)


# -----------------------------------------------------------------------------
# Buscar
# -----------------------------------------------------------------------------
func _on_search() -> void:
	var dlg = ConfirmationDialog.new()
	dlg.title = "Buscar"
	dlg.dialog_text = "Key o texto:"
	dlg.ok_button_text = "Buscar"
	var le = LineEdit.new()
	le.placeholder_text = "guardia"
	dlg.add_child(le)
	dlg.register_text_enter(le)
	dlg.confirmed.connect(func():
		_buscar_y_centrar(le.text.strip_edges())
		dlg.queue_free()
	)
	add_child(dlg)
	dlg.popup_centered()


func _buscar_y_centrar(termino: String) -> void:
	if termino == "":
		return
	termino = termino.to_lower()
	var found = null
	for c in _graph.get_children():
		if c is GraphNode and "key" in c:
			if termino in c.key.to_lower() or termino in c.text.to_lower():
				found = c
				break
	if found == null:
		_status.text = "No se encontró: " + termino
		return
	_graph.set_selected(found)
	_graph.center_on(found.position_offset + found.size / 2.0)
	_status.text = "Encontrado: " + found.key
