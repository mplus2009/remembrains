extends Control
# =============================================================================
# ui_dialogue.gd
# - "Pulse Z para hablar" / aviso del elevador.
# - Z inicia diálogo. Z avanza / selecciona.
# - Opciones navegadas con ui_left / ui_right.
# - Opción BATALLA:<name> → círculo negro centrado en el jugador → batalla.
# =============================================================================

@onready var buttons = $buttons
@onready var texts = $zone_dialogue/text
@onready var text_accion = $text_accion/accion_text
@onready var zone_dialogue = $zone_dialogue

var _opcion_actual: int = 0
var _mostrando_opciones: bool = false

@onready var btn1 = $buttons/btn1
@onready var btn2 = $buttons/btn2
@onready var btn3 = $buttons/btn3


func _ready() -> void:
	buttons.visible = false
	# Resetear estado de diálogo al cargar la escena.
	Autoload.dialogue = false
	Autoload.text_charlar = false
	Autoload.text_accion = false
	Autoload.dialogue_key_actual = ""
	Autoload.dialogue_options = []
	Autoload.text_dialogue = ""
	Autoload.player_moved = true


func _physics_process(_delta: float) -> void:
	zone_dialogue.visible = Autoload.dialogue and Autoload.zone_dialogue

	if Autoload.text_accion == true:
		text_accion.text = Autoload.txt_text_accion
	elif Autoload.text_charlar == true and Autoload.dialogue == false:
		text_accion.text = "Pulse [color=green][b]Z[/b][/color] para hablar"
	else:
		text_accion.text = ""

	if Autoload.dialogue == true:
		texts.text = Autoload.text_dialogue
		# Aplicar "set" de la línea actual (una vez).
		if Autoload.dialogues_data.has(Autoload.dialogue_key_actual):
			var linea = Autoload.dialogues_data[Autoload.dialogue_key_actual]
			if linea.has("set") and linea["set"] is Dictionary:
				for k in linea["set"].keys():
					Autoload.set_var(k, linea["set"][k])

	if Autoload.dialogue == true and Autoload.dialogue_options.size() > 0:
		_mostrando_opciones = true
		buttons.visible = true
		_actualizar_botones()
	else:
		_mostrando_opciones = false
		buttons.visible = false

	# ui_speed cancela el aviso "Pulse Z" y desbloquea al jugador.
	if Autoload.text_charlar == true and Autoload.dialogue == false and Input.is_action_just_pressed('ui_speed'):
		Autoload.text_charlar = false
		Autoload.player_moved = true
		return

	if Autoload.text_charlar == true and Autoload.dialogue == false and Input.is_action_just_pressed('ui_z'):
		Autoload.dialogue = true
		Autoload.text_charlar = false
		Autoload.player_moved = false
		_opcion_actual = 0
		Autoload.ir_a_linea(Autoload.code_dialogue)
		return

	if Autoload.dialogue == true and Input.is_action_just_pressed('ui_z'):
		if _mostrando_opciones == true:
			_seleccionar_opcion_actual()
		else:
			_avanzar_linea()

	# Navegación de opciones con ui_left / ui_right.
	if _mostrando_opciones == true:
		if Input.is_action_just_pressed('ui_left'):
			_opcion_actual = (_opcion_actual + 1) % Autoload.dialogue_options.size()
			_actualizar_botones()
		if Input.is_action_just_pressed('ui_right'):
			_opcion_actual = (_opcion_actual - 1 + Autoload.dialogue_options.size()) % Autoload.dialogue_options.size()
			_actualizar_botones()


func _actualizar_botones():
	var opts = Autoload.dialogue_options
	var labels = [btn1, btn2, btn3]
	var nombres = ["btn1_txt", "btn2_txt", "btn3_txt"]
	for i in range(3):
		if i < opts.size():
			labels[i].visible = true
			var txt = labels[i].get_node_or_null(nombres[i])
			if txt == null and i == 2:
				txt = labels[i].get_node_or_null("btn2_txt")
			if txt != null:
				txt.text = opts[i]["text"]
			labels[i].modulate = Color(1, 1, 0, 1) if i == _opcion_actual else Color(1, 1, 1, 1)
		else:
			labels[i].visible = false


func _seleccionar_opcion_actual():
	var opts = Autoload.dialogue_options
	if _opcion_actual < 0 or _opcion_actual >= opts.size():
		return
	var destino = opts[_opcion_actual]["next"]
	_ir_a_destino(destino)


func _avanzar_linea():
	if Autoload.dialogues_data.has(Autoload.dialogue_key_actual):
		var linea = Autoload.dialogues_data[Autoload.dialogue_key_actual]
		_ir_a_destino(linea["next"])


func _ir_a_destino(destino:String):
	if destino == "" or destino == "END":
		_cerrar_dialogo()
	elif destino.begins_with("BATALLA:"):
		var nombre_enemigo = destino.split(":")[1]
		_iniciar_batalla(nombre_enemigo)
	elif destino.begins_with("SET:"):
		# Aplica la variable y cierra.
		_aplicar_set(destino.substr(4))
		_cerrar_dialogo()
	elif destino.begins_with("IR_A:"):
		# Salta a otra línea.
		var nueva_key = destino.substr(5)
		Autoload.ir_a_linea(nueva_key)
		_opcion_actual = 0
	elif destino.begins_with("reiniciar:"):
		var que = destino.split(":")[1]
		_reiniciar(que)
	else:
		Autoload.ir_a_linea(destino)
		_opcion_actual = 0


func _aplicar_set(expr: String):
	# expr = "var=valor"
	var idx = expr.find("=")
	if idx <= 0:
		return
	var nombre = expr.substr(0, idx).strip_edges()
	var valor_str = expr.substr(idx + 1).strip_edges()
	var actual = Autoload.get_var(nombre, null)
	var valor = valor_str
	if actual is int and valor_str.is_valid_int():
		valor = int(valor_str)
	elif actual is float and valor_str.is_valid_float():
		valor = float(valor_str)
	elif actual is bool:
		valor = (valor_str.to_lower() == "true" or valor_str == "1")
	Autoload.set_var(nombre, valor)


func _reiniciar(que: String):
	_cerrar_dialogo()

	# Animación de ojos que se cierran.
	var et = preload("res://assets/scripts/ui/eye_transition.gd").new()
	add_child(et)
	et.cerrar_ojos(1.2, func():
		# Resetear valores.
		Autoload.resetear_partida()
		# Escena a cargar: si "que" es una key de esenas_url, usar esa;
		# si no, recargar la escena actual.
		var escena = ""
		if Autoload.esenas_url.has(que):
			escena = Autoload.esenas_url[que]
		elif que == "":
			escena = get_tree().current_scene.scene_file_path
		else:
			# Si no es key de esenas_url, recargar la actual.
			escena = get_tree().current_scene.scene_file_path
		CambioEsena.transition_to_scene(escena, 0.01)
		et.queue_free()
	)


func _cerrar_dialogo():
	Autoload.dialogue = false
	Autoload.text_charlar = false
	Autoload.player_moved = true
	Autoload.dialogue_key_actual = ""
	Autoload.dialogue_options = []
	Autoload.text_dialogue = ""


func _iniciar_batalla(nombre_enemigo:String):
	_cerrar_dialogo()
	Battles.name_enemy = nombre_enemigo

	# Guardar posición del jugador y escena actual.
	var jugador = get_tree().get_first_node_in_group("player")
	if jugador != null:
		Autoload.spawn_x_actual = jugador.global_position.x
		Autoload.spawn_y_actual = jugador.global_position.y
	Autoload.esena_actual = get_tree().current_scene.scene_file_path
	Autoload.battle_in = true

	var pos = Vector2.ZERO
	if jugador != null:
		pos = jugador.global_position

	var bt = preload("res://assets/scripts/ui/battle_transition.gd").new()
	add_child(bt)
	bt.cerrar_en(pos, 0.8, func():
		CambioEsena.transition_to_scene(Autoload.esenas_url['ui_battle'], 0.01)
	)
