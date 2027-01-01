extends Node
# =============================================================================
# AUTOLOAD.gd
# Autoload con el estado global del juego.
# Los diálogos se cargan desde JSON en res://assets/lang/dialogues_<idioma>.json
# =============================================================================

# --- Datos de partida ---
var capitulo
var inventary
var habilidad
var mision_list
var player_moved = true
var text_charlar = false
var text_continuar = false

# --- Habitaciones ---
var pre_h
var pos_h : String = 'habitacion_player_hospital_ville5'
var animed_h = false
var elevador_animed = false
var esena_actual = ''

# --- Interfaz ---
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

# --- Spawn ---
var spawn_x_actual
var spawn_y_actual

# --- Batalla ---
var huiste_de_batalla = false
var enemigo_que_te_persigue = ''
var enemigos_derrotados = []

# --- Diálogos ---
# Idioma actual: "es" o "en".
var idioma = "es"
# Diccionario: key -> {"text": "...", "next": "..." o "options": [...]}
var dialogues_data = {}
# Key de la línea de diálogo actual.
var dialogue_key_actual = ""
# Opciones de la línea actual.
var dialogue_options = []

# --- Escenas ---
var esenas_url = {
	'hospital_piso2_ville5': 'res://assets/senes/villes/ville5/hospital/hospital_ville_5_interior.tscn',
	'ui_battle': 'res://assets/senes/UI/ui_battle.tscn'
}

# --- Joystick ---
var joystick_direction: Vector2 = Vector2.ZERO


# -----------------------------------------------------------------------------
# _ready(): carga los diálogos al iniciar.
# -----------------------------------------------------------------------------
func _ready() -> void:
	cargar_dialogues()


# -----------------------------------------------------------------------------
# cargar_dialogues():
# Lee el JSON del idioma actual y llena dialogues_data.
# Formato:
# {
#   "key": {"text": "...", "next": "..."}
#   "key2": {"text": "...", "options": [{"text": "...", "next": "..."}]}
# }
# Ignora el campo "pos" (es del editor de diálogos).
# -----------------------------------------------------------------------------
func cargar_dialogues():
	dialogues_data = {}
	var ruta = "res://assets/lang/dialogues_" + idioma + ".json"

	if not FileAccess.file_exists(ruta):
		push_warning("[AUTOLOAD] No existe: " + ruta)
		return

	var archivo = FileAccess.open(ruta, FileAccess.READ)
	if archivo == null:
		push_warning("[AUTOLOAD] No se pudo abrir: " + ruta)
		return

	var contenido = archivo.get_as_text()
	archivo.close()

	var data = JSON.parse_string(contenido)
	if data == null or not data is Dictionary:
		push_warning("[AUTOLOAD] JSON inválido: " + ruta)
		return

	# Normaliza cada entrada: garantiza text, next y options.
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


# -----------------------------------------------------------------------------
# walking():
# Devuelve el texto de la línea actual.
# -----------------------------------------------------------------------------
func walking():
	if dialogues_data.has(dialogue_key_actual):
		return dialogues_data[dialogue_key_actual]["text"]
	return ""


# -----------------------------------------------------------------------------
# ir_a_linea(key):
# Cambia la línea actual de diálogo y actualiza las opciones.
# -----------------------------------------------------------------------------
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
