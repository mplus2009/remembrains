extends Node2D
# =============================================================================
# npc.gd
# NPC / enemigo del mapa.
# Modos: npc / enemigo / npc_enemigo / enemigo_npc
# Persecución, vigía, comportamiento post-derrota configurable.
# =============================================================================

@onready var area_visibility = $area_visibility
@onready var interact = $ineract
@onready var _sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D
## Modo del personaje.
## - "npc": solo habla (pulsar Z).
## - "enemigo": solo pelea al contacto.
## - "npc_enemigo": habla primero; si el jugador elige una opción con
##   "BATALLA:<name>" en el diálogo, pelea.
## - "enemigo_npc": pelea primero; tras ganarle, habla con _code_dialogue_post.
## Ejemplo: "npc" para un aldeano, "enemigo" para un guardia hostil.
@export var _modo : String = 'npc'
## Key del diálogo inicial (del JSON de diálogos).
## Solo se usa si el modo incluye hablar al inicio ("npc" o "npc_enemigo").
## Ejemplo: "guardia_1".
@export var _code_dialogue : String = ''
## Key del diálogo tras ser derrotado.
## Solo se usa si _comportamiento_derrotado es "hablar" o "aleatorio".
## Ejemplo: "guardia_derrotado_1".
@export var _code_dialogue_post : String = ''
## Ruta de la imagen del NPC (opcional).
## Si se deja vacío, usa el Sprite2D ya configurado en la escena.
## Ejemplo: "res://assets/sprites/npc/guardia.png".
@export var _assets_image : String = ''
## Nombre del enemigo. Debe coincidir con una clave del diccionario
## "enemies" de BATTLES.gd para poder pelear.
## Ejemplo: "guardia Pedro".
@export var _name : String = ''
## Clave de la escena actual en Autoload.esenas_url.
## Se usa para saber a qué escena volver tras la batalla.
## Ejemplo: "hospital_piso2_ville5".
@export var _esena_actual : String = ''
## Punto al que se mueve el NPC antes de desaparecer (si
## _comportamiento_derrotado es "desaparecer").
## Si se deja en (0, 0), se mueve 200 px hacia arriba por defecto.
## Ejemplo: Vector2(500, 300).
@export var _punto_desaparicion : Vector2 = Vector2.ZERO
## Objeto que da al hablar (opcional).
## Se añade a Autoload.inventary al entrar en contacto.
## Ejemplo: "pocion".
@export var _objeto_dar : String = ''
## Cantidad del objeto que da (si _objeto_dar no está vacío).
## Ejemplo: 1.
@export var _cantidad_objeto : int = 1
## Comportamiento al ser derrotado.
## - "hablar": muestra _code_dialogue_post al acercarse y pulsar Z.
## - "desaparecer": se mueve a _punto_desaparicion y se elimina.
## - "nada": se queda como decorado, no hace nada.
## - "aleatorio": al azar según _prob_hablar y _prob_desaparecer.
## Ejemplo: "desaparecer" para un enemigo que muere.
@export var _comportamiento_derrotado : String = "nada"
## Probabilidad (0.0–1.0) de hablar si _comportamiento_derrotado es "aleatorio".
## Ejemplo: 0.5 = 50%.
@export_range(0.0, 1.0) var _prob_hablar : float = 0.5
## Probabilidad (0.0–1.0) de desaparecer si _comportamiento_derrotado es "aleatorio".
## El resto (1 - _prob_hablar - _prob_desaparecer) es "nada".
## Ejemplo: 0.3 = 30%.
@export_range(0.0, 1.0) var _prob_desaparecer : float = 0.3
## Activa la persecución permanente al ver al jugador.
## Si es true, persigue al jugador cuando está en area_visibility,
## y al alcanzarlo inicia batalla.
## Compatible con _modo_vigia.
## Ejemplo: true para un guardia que patrulla y te persigue.
@export var _perseguir : bool = false
## Velocidad de persecución en píxeles por segundo.
## Ejemplo: 120.0 (más lento que el jugador, que va a 300).
@export var velocidad_persecucion : float = 120.0
## Segundos que el NPC busca al jugador tras perderlo de vista.
## Si pasa este tiempo sin verlo, vuelve a su posición original.
## Ejemplo: 2.5.
@export var tiempo_busqueda : float = 2.5
## Velocidad a la que vuelve a su posición original tras perder de vista.
## Ejemplo: 90.0.
@export var velocidad_retorno : float = 90.0
## Activa el modo vigía: el NPC mira hacia los lados en el orden de
## _direcciones_vigia, cambiando cada _tiempo_por_direccion segundos.
## Compatible con _perseguir (cuando persigue, deja de vigilar).
## Ejemplo: true para un guardia que vigila.
@export var _modo_vigia : bool = false
## Orden de direcciones que mira el vigía.
## Valores válidos: "up", "down", "left", "right".
## Ejemplo: ["left", "right"] para mirar izquierda y derecha alternando.
@export var _direcciones_vigia : Array = ["left", "right"]
## Segundos que mira en cada dirección antes de pasar a la siguiente.
## Ejemplo: 1.5.
@export var _tiempo_por_direccion : float = 1.5
## Pausa (segundos) entre direcciones del vigía.
## 0.0 = sin pausa.
## Ejemplo: 0.2.
@export var _pausa_entre_direcciones : float = 0.2
## Condición para interactuar SIN colisión (opcional).
## Formato: "var==valor", "var!=valor", "var>=valor", "var<=valor", "var>valor", "var<valor".
## Si está vacío, el NPC solo interactúa por colisión (como antes).
## Ejemplo: "hablo_guardia==true".
@export var _condicion_interaccion : String = ""
## Acción que hace cuando se cumple la condición.
## - "hablar": muestra _code_dialogue sin necesitar colisión.
## - "moverse": se mueve a _punto_movimiento.
## - "hablar_moverse": habla y luego se mueve.
## - "moverse_hablar": se mueve y luego habla.
## Ejemplo: "hablar".
@export var _accion_condicion : String = "hablar"
## Intervalo (segundos) entre comprobaciones de la condición.
## Ejemplo: 0.5.
@export var _intervalo_condicion : float = 0.5
## Punto al que se mueve el NPC cuando la acción es "moverse".
## Ejemplo: Vector2(500, 300).
@export var _punto_movimiento : Vector2 = Vector2.ZERO
## Velocidad a la que se mueve hacia _punto_movimiento.
## Ejemplo: 80.0.
@export var _velocidad_movimiento : float = 80.0
## Si es true, bloquea al jugador al hablar por condición (como en colisión).
## Ejemplo: false.
@export var _bloquear_en_condicion : bool = false

## Si es true, el NPC se acerca al jugador cuando lo ve y le habla
## automáticamente al llegar (sin que el jugador pulse Z).
## Compatible con _modo_vigia. Si _perseguir es true, persigue y pelea.
## Ejemplo: true para un NPC que se acerca a saludar.
@export var _hablar_al_ver : bool = false

## Distancia a la que se considera que el NPC "ha llegado" al jugador
## para hablar (en píxeles).
## Ejemplo: 60.0.
@export var _distancia_hablar : float = 60.0

## Velocidad a la que el NPC se acerca al jugador para hablar.
## Ejemplo: 80.0.
@export var _velocidad_acercarse : float = 80.0

var _estado : String = "npc"
var _persiguiendo : bool = false
var _tiempo_persecucion : float = 0.0
var _posicion_original : Vector2 = Vector2.ZERO
var _volviendo : bool = false
var _buscando : bool = false
var _tiempo_busqueda : float = 0.0
var _indice_vigia : int = 0
var _tiempo_vigia : float = 0.0
var _en_pausa_vigia : bool = false
var _tiempo_pausa_vigia : float = 0.0
var _jugador_en_rango : bool = false
var _comportamiento_efectivo : String = "nada"
var _tiempo_condicion : float = 0.0
var _condicion_ya_actuada : bool = false
var _moviendose_a_punto : bool = false
var _punto_destino : Vector2 = Vector2.ZERO
var _acercandose_para_hablar : bool = false
var _ya_hablo_por_ver : bool = false
var _en_transicion_batalla : bool = false


func _ready() -> void:
	_posicion_original = global_position

	if _assets_image != "" and _sprite != null:
		_sprite.texture = load(_assets_image)

	if _name in Autoload.enemigos_derrotados:
		_aplicar_comportamiento_derrotado()
	else:
		_estado = _modo
		if _estado == "npc_enemigo" or _estado == "enemigo_npc":
			_estado = "npc" if _estado == "npc_enemigo" else "enemigo"
		if Autoload.huiste_de_batalla == true and Autoload.enemigo_que_te_persigue == _name:
			_iniciar_persecucion()

	if area_visibility != null:
		area_visibility.body_entered.connect(_on_visibility_body_entered)
		area_visibility.body_exited.connect(_on_visibility_body_exited)
		print("[npc.gd] ", name, " conectado a area_visibility. monitoring=", area_visibility.monitoring, " mask=", area_visibility.collision_mask)
	else:
		push_warning("[npc.gd] " + name + " no tiene area_visibility.")

	if _modo_vigia == true and _direcciones_vigia.size() > 0 and _estado != "derrotado":
		_aplicar_direccion_vigia(_direcciones_vigia[0])
		_tiempo_vigia = _tiempo_por_direccion


func _aplicar_comportamiento_derrotado() -> void:
	_estado = "derrotado"
	if _comportamiento_derrotado == "aleatorio":
		var r = randf()
		if r < _prob_hablar:
			_comportamiento_efectivo = "hablar"
		elif r < _prob_hablar + _prob_desaparecer:
			_comportamiento_efectivo = "desaparecer"
		else:
			_comportamiento_efectivo = "nada"
	else:
		_comportamiento_efectivo = _comportamiento_derrotado
	print("[npc.gd] ", name, " derrotado. Comportamiento: ", _comportamiento_efectivo)
	match _comportamiento_efectivo:
		"desaparecer":
			call_deferred("_mover_y_desaparecer")
		_:
			pass


func _on_visibility_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_jugador_en_rango = true
		print("[npc.gd] ", name, " VE al jugador")


func _on_visibility_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_jugador_en_rango = false
		print("[npc.gd] ", name, " PIERDE de vista al jugador")


func _physics_process(delta: float) -> void:
	if _en_transicion_batalla == true:
		return
	var jugador = get_tree().get_first_node_in_group("player")

	# --- Movimiento hacia punto destino (acción "moverse") ---
	if _moviendose_a_punto == true:
		_procesar_movimiento_a_punto(delta)
		return

	# --- Interacción por condición (sin colisión) ---
	if _condicion_interaccion != "":
		_procesar_condicion(delta)

	# --- Acercarse a hablar al ver al jugador ---
	if _hablar_al_ver == true and _perseguir == false and _estado != "derrotado" and jugador != null:
		if _procesar_acercarse_hablar(jugador, delta) == true:
			return

	if _perseguir == true and _estado != "derrotado" and jugador != null:
		_procesar_persecucion_permanente(jugador, delta)
		return

	if _persiguiendo == true:
		_tiempo_persecucion -= delta
		if _tiempo_persecucion <= 0.0:
			_persiguiendo = false
			Autoload.huiste_de_batalla = false
			Autoload.enemigo_que_te_persigue = ""
			return
		if jugador == null:
			return
		if _jugador_en_visibilidad() == false:
			return
		_mover_hacia(jugador, delta)
		if global_position.distance_to(jugador.global_position) < 40.0:
			_persiguiendo = false
			Autoload.huiste_de_batalla = false
			Autoload.enemigo_que_te_persigue = ""
			_iniciar_batalla()
		return

	if _modo_vigia == true and _estado != "derrotado":
		_procesar_vigia(delta)


func _procesar_persecucion_permanente(jugador: Node2D, delta: float) -> void:
	if _volviendo == true:
		_mover_a_posicion_original(delta)
		if _jugador_en_visibilidad():
			_volviendo = false
			_buscando = false
		return
	if _buscando == true:
		if _jugador_en_visibilidad():
			_buscando = false
			return
		_tiempo_busqueda -= delta
		if _tiempo_busqueda <= 0.0:
			_buscando = false
			_volviendo = true
		return
	if _jugador_en_visibilidad():
		_mover_hacia(jugador, delta)
		if global_position.distance_to(jugador.global_position) < 40.0:
			_iniciar_batalla()
	else:
		_buscando = true
		_tiempo_busqueda = tiempo_busqueda


func _procesar_vigia(delta: float) -> void:
	if _direcciones_vigia.size() == 0:
		return
	if _en_pausa_vigia == true:
		_tiempo_pausa_vigia -= delta
		if _tiempo_pausa_vigia <= 0.0:
			_en_pausa_vigia = false
			_indice_vigia = (_indice_vigia + 1) % _direcciones_vigia.size()
			_aplicar_direccion_vigia(_direcciones_vigia[_indice_vigia])
			_tiempo_vigia = _tiempo_por_direccion
		return
	_tiempo_vigia -= delta
	if _tiempo_vigia <= 0.0:
		if _pausa_entre_direcciones > 0.0:
			_en_pausa_vigia = true
			_tiempo_pausa_vigia = _pausa_entre_direcciones
		else:
			_indice_vigia = (_indice_vigia + 1) % _direcciones_vigia.size()
			_aplicar_direccion_vigia(_direcciones_vigia[_indice_vigia])
			_tiempo_vigia = _tiempo_por_direccion


func _aplicar_direccion_vigia(dir: String) -> void:
	if _sprite == null:
		return
	match dir:
		"right":
			_sprite.flip_h = false
			_sprite.rotation = 0.0
		"left":
			_sprite.flip_h = true
			_sprite.rotation = 0.0
		"up":
			_sprite.flip_h = false
			_sprite.rotation = -PI / 2.0
		"down":
			_sprite.flip_h = false
			_sprite.rotation = PI / 2.0
		_:
			_sprite.flip_h = false
			_sprite.rotation = 0.0


func _mover_hacia(jugador: Node2D, delta: float) -> void:
	var dir = (jugador.global_position - global_position).normalized()
	global_position += dir * velocidad_persecucion * delta


func _mover_a_posicion_original(delta: float) -> void:
	var dist = global_position.distance_to(_posicion_original)
	if dist < 4.0:
		global_position = _posicion_original
		_volviendo = false
		if _modo_vigia == true and _direcciones_vigia.size() > 0:
			_aplicar_direccion_vigia(_direcciones_vigia[_indice_vigia])
			_tiempo_vigia = _tiempo_por_direccion
		return
	var dir = (_posicion_original - global_position).normalized()
	global_position += dir * velocidad_retorno * delta


func _jugador_en_visibilidad() -> bool:
	return _jugador_en_rango


func _iniciar_persecucion() -> void:
	_persiguiendo = true
	_tiempo_persecucion = 3.0


func _iniciar_batalla() -> void:
	if _name == "" or not Battles.enemies.has(_name):
		push_error("[npc.gd] Enemigo inválido: '" + _name + "'")
		return
	if Autoload.battle_in == true:
		return

	var jugador = get_tree().get_first_node_in_group("player")
	if jugador != null:
		Autoload.spawn_x_actual = jugador.global_position.x
		Autoload.spawn_y_actual = jugador.global_position.y
	Autoload.esena_actual = get_tree().current_scene.scene_file_path

	Battles.name_enemy = _name
	Autoload.battle_in = true
	_en_transicion_batalla = true
	Autoload.player_moved = false

	var pos = Vector2.ZERO
	if jugador != null:
		pos = jugador.global_position
	var bt = preload("res://assets/scripts/ui/battle_transition.gd").new()
	get_tree().current_scene.add_child(bt)
	bt.cerrar_en(pos, 0.8, func():
		CambioEsena.transition_to_scene(Autoload.esenas_url['ui_battle'], 0.01)
	)


func _mover_y_desaparecer() -> void:
	Autoload.player_moved = true
	Autoload.dialogue = false
	Autoload.text_charlar = false
	Autoload.dialogue_key_actual = ""
	Autoload.dialogue_options = []
	Autoload.text_dialogue = ""
	var destino = _punto_desaparicion
	if destino == Vector2.ZERO:
		destino = global_position + Vector2(0, -200)
	print("[npc.gd] ", name, " desapareciendo hacia ", destino)
	var twn = create_tween()
	twn.tween_property(self, "global_position", destino, 0.6)
	twn.tween_callback(func():
		print("[npc.gd] ", name, " queue_free()")
		queue_free()
	)


func _dar_objeto() -> void:
	if _objeto_dar == "":
		return
	if not Autoload.inventary.has(_objeto_dar):
		Autoload.inventary[_objeto_dar] = 0
	Autoload.inventary[_objeto_dar] += _cantidad_objeto
	print("[npc.gd] ", name, " da objeto: ", _objeto_dar, " x", _cantidad_objeto)


func _on_ineract_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	if _estado == "npc":
		Autoload.code_dialogue = _code_dialogue
		Autoload.text_charlar = true
		Autoload.player_moved = false
		_dar_objeto()

	elif _estado == "enemy":
		# Si persigue o se acerca para hablar, no iniciar batalla por colisión.
		if _perseguir == true or _hablar_al_ver == true:
			pass
		else:
			_iniciar_batalla()

	elif _estado == "derrotado":
		if _comportamiento_efectivo == "hablar" and _code_dialogue_post != "":
			Autoload.code_dialogue = _code_dialogue_post
			Autoload.text_charlar = true
			Autoload.player_moved = false


func _on_ineract_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	Autoload.text_charlar = false
	if Autoload.dialogue == true:
		Autoload.dialogue = false
		Autoload.dialogue_key_actual = ""
		Autoload.dialogue_options = []
		Autoload.text_dialogue = ""
	Autoload.player_moved = true


# -----------------------------------------------------------------------------
# Interacción por condición (sin colisión)
# -----------------------------------------------------------------------------
func _procesar_condicion(delta: float) -> void:
	if _condicion_ya_actuada == true:
		return
	if _estado == "derrotado" and _comportamiento_efectivo == "desaparecer":
		return
	_tiempo_condicion -= delta
	if _tiempo_condicion > 0.0:
		return
	_tiempo_condicion = _intervalo_condicion
	if Autoload.cumple_condicion(_condicion_interaccion) == false:
		return
	_condicion_ya_actuada = true
	_ejecutar_accion_condicion()


func _ejecutar_accion_condicion() -> void:
	print("[npc.gd] ", name, " condición cumplida: ", _condicion_interaccion, " → ", _accion_condicion)
	match _accion_condicion:
		"hablar":
			_hablar_por_condicion()
		"moverse":
			_mover_a_punto(_punto_movimiento)
		"hablar_moverse":
			_hablar_por_condicion()
			_mover_a_punto(_punto_movimiento)
		"moverse_hablar":
			_mover_a_punto(_punto_movimiento)
			# El hablar se dispara al llegar (en _procesar_movimiento_a_punto).
		_:
			_hablar_por_condicion()


func _hablar_por_condicion() -> void:
	if _code_dialogue == "":
		return
	Autoload.code_dialogue = _code_dialogue
	Autoload.dialogue = true
	Autoload.text_charlar = false
	if _bloquear_en_condicion == true:
		Autoload.player_moved = false
	Autoload.ir_a_linea(_code_dialogue)


func _mover_a_punto(destino: Vector2) -> void:
	if destino == Vector2.ZERO:
		destino = global_position + Vector2(0, -100)
	_punto_destino = destino
	_moviendose_a_punto = true


func _procesar_movimiento_a_punto(delta: float) -> void:
	var dist = global_position.distance_to(_punto_destino)
	if dist < 4.0:
		global_position = _punto_destino
		_moviendose_a_punto = false
		# Si la acción era "moverse_hablar", hablar al llegar.
		if _accion_condicion == "moverse_hablar":
			_hablar_por_condicion()
		return
	var dir = (_punto_destino - global_position).normalized()
	global_position += dir * _velocidad_movimiento * delta


# -----------------------------------------------------------------------------
# Acercarse a hablar al ver al jugador (sin colisión)
# -----------------------------------------------------------------------------
func _procesar_acercarse_hablar(jugador: Node2D, delta: float) -> bool:
	if _ya_hablo_por_ver == true:
		return false
	if _jugador_en_visibilidad() == false:
		_acercandose_para_hablar = false
		return false
	var dist = global_position.distance_to(jugador.global_position)
	if dist <= _distancia_hablar:
		_acercandose_para_hablar = false
		_ya_hablo_por_ver = true
		_hablar_por_ver()
		return true
	_acercandose_para_hablar = true
	var dir = (jugador.global_position - global_position).normalized()
	global_position += dir * _velocidad_acercarse * delta
	return true


func _hablar_por_ver() -> void:
	if _code_dialogue == "":
		return
	Autoload.code_dialogue = _code_dialogue
	Autoload.dialogue = true
	Autoload.text_charlar = false
	Autoload.ir_a_linea(_code_dialogue)
