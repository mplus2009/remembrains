extends Node
# =============================================================================
# AUTOLOAD.gd
# Estado global del juego. Diálogos desde JSON.
# =============================================================================

var capitulo
var inventary ={}
var habilidad
var mision_list
var player_moved = true
var text_charlar = false
var text_continuar = false

var pre_h
var pos_h : String = 'habitacion_player_hospital_ville5'
var animed_h = false
var elevador_animed = false
var esena_actual = ''

var dialogue = false
var options_dialogue = false
var misions = false
var destino_elevador = ''
var text_dialogue = ''
var esena_next = ''
var text_accion = false
var txt_text_accion = ''
var zone_dialogue = true
var spawn = 'spwn-bed'
var battle_in = false
var info_battle = 'scape'
var code_dialogue = ''
var _victoria_batalla
var _code_enemy

var spawn_x_actual
var spawn_y_actual

var huiste_de_batalla = false
var enemigo_que_te_persigue = ''
var enemigos_derrotados = []

var idioma = "es"
var dialogues_data = {}
var dialogue_key_actual = ""
var dialogue_options = []





var reinicio_dosis





# Variables de estado globales (para condiciones de diálogo/NPC).
var vars = {'inicio':true}

var esenas_url = {
	'hospital_piso2_ville5': 'res://assets/senes/villes/ville5/hospital/hospital_ville_5_interior.tscn',
	'ui_battle': 'res://assets/senes/UI/ui_battle.tscn',
	'pasillo_1_hospital_ville_5':'res://assets/senes/villes/ville5/hospital/piso2/pasillo_1_hospital_ville_5.tscn',
	'hospital_interior':'res://assets/senes/villes/ville5/hospital/hospital_ville_5_interior.tscn'
}

var joystick_direction: Vector2 = Vector2.ZERO


func _ready() -> void:
	cargar_dialogues()
	inventario_prueba()


func cargar_dialogues():
	print("[AUTOLOAD] cargar_dialogues() llamado. Idioma: " + idioma)
	dialogues_data = {}
	var ruta = "res://assets/lang/dialogues_" + idioma + ".json"
	print("[AUTOLOAD] Ruta: " + ruta)

	if not FileAccess.file_exists(ruta):
		push_warning("[AUTOLOAD] No existe: " + ruta)
		return

	var archivo = FileAccess.open(ruta, FileAccess.READ)
	if archivo == null:
		push_warning("[AUTOLOAD] No se pudo abrir: " + ruta)
		return

	var contenido = archivo.get_as_text()
	archivo.close()
	print("[AUTOLOAD] Contenido leído: %d caracteres" % contenido.length())

	var data = JSON.parse_string(contenido)
	if data == null or not data is Dictionary:
		push_warning("[AUTOLOAD] JSON inválido: " + ruta)
		return

	for key in data.keys():
		var entry = data[key]
		if not entry is Dictionary:
			continue
		if not entry.has("text"):
			entry["text"] = ""
		if not entry.has("options"):
			if not entry.has("next"):
				entry["next"] = "END"
			entry["options"] = []
		dialogues_data[key] = entry

	print("[AUTOLOAD] Diálogos cargados: %d líneas (idioma: %s)" % [dialogues_data.size(), idioma])


func walking():
	if dialogues_data.has(dialogue_key_actual):
		return dialogues_data[dialogue_key_actual]["text"]
	return ""


func ir_a_linea(key:String):
	if dialogues_data.has(key):
		dialogue_key_actual = key
		dialogue_options = dialogues_data[key]["options"]
		text_dialogue = dialogues_data[key]["text"]
	else:
		push_warning("[AUTOLOAD] Key de diálogo no encontrada: " + key)
		dialogue_key_actual = ""
		dialogue_options = []
		text_dialogue = ""


# -----------------------------------------------------------------------------
# Variables de estado (condiciones)
# -----------------------------------------------------------------------------
func get_var(nombre: String, defecto = null):
	if vars.has(nombre):
		return vars[nombre]
	return defecto


func set_var(nombre: String, valor) -> void:
	vars[nombre] = valor
	print("[AUTOLOAD] var ", nombre, " = ", valor)


func cumple_condicion(condicion: String) -> bool:
	# Formato: "var==valor", "var!=valor", "var>=valor", "var<=valor", "var>valor", "var<valor".
	if condicion == "":
		return true
	var ops = ["==", "!=", ">=", "<=", ">", "<"]
	for op in ops:
		var idx = condicion.find(op)
		if idx > 0:
			var nombre = condicion.substr(0, idx).strip_edges()
			var val_str = condicion.substr(idx + op.length()).strip_edges()
			var val_actual = get_var(nombre, null)
			if val_actual == null:
				return false
			# Convertir val_str al tipo de val_actual si es posible.
			var val_esperado = val_str
			if val_actual is int:
				if val_str.is_valid_int():
					val_esperado = int(val_str)
			elif val_actual is float:
				if val_str.is_valid_float():
					val_esperado = float(val_str)
			elif val_actual is bool:
				val_esperado = (val_str.to_lower() == "true" or val_str == "1")
			match op:
				"==": return val_actual == val_esperado
				"!=": return val_actual != val_esperado
				">=": return val_actual >= val_esperado
				"<=": return val_actual <= val_esperado
				">": return val_actual > val_esperado
				"<": return val_actual < val_esperado
	return false


# -----------------------------------------------------------------------------
# resetear_partida():
# Limpia el estado global del juego (para "reiniciar").
# -----------------------------------------------------------------------------
func resetear_partida() -> void:
	print("[AUTOLOAD] resetear_partida()")
	vars.clear()
	vars["inicio"] = true
	enemigos_derrotados.clear()
	inventary = {}
	mision_list = {}
	huiste_de_batalla = false
	enemigo_que_te_persigue = ""
	battle_in = false
	player_moved = true
	dialogue = false
	text_charlar = false
	text_accion = false
	dialogue_key_actual = ""
	dialogue_options = []
	text_dialogue = ""
	spawn_x_actual = null
	spawn_y_actual = null
	esena_actual = ""
	_code_enemy = ""
	_victoria_batalla = ""


# -----------------------------------------------------------------------------
# inventario_prueba():
# Llena el inventario con objetos de prueba.
# -----------------------------------------------------------------------------
func inventario_prueba() -> void:
	inventary = {
		"pocion": 3,
		"venda": 2,
		"vendaje_rapido": 1,
		"llave_hospital": 1,
		"bisturi": 1,
		"revolver": 1,
		"papel": 2,
		"moneda": 5,
	}
	print("[AUTOLOAD] Inventario de prueba: ", inventary)
