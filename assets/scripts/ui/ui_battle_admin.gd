extends Control
# =============================================================================
# ui_battle_admin.gd
# =============================================================================

@onready var barr = $bar_probavilidad
@onready var dialogo = $dialogue
@onready var dialogue_txt = $dialogue/dialogue_txt
@onready var enemy_ps_max_text = $area_battle/ps_enemy/ps_text/ps_max
@onready var enemy_ps_min_text = $area_battle/ps_enemy/ps_text/ps_min
@onready var name_enemy = $area_battle/ps_enemy/name_enemy
@onready var enemy_liquid = $area_battle/ps_enemy/liquid
@onready var player_ps_max_text = $area_battle/ps_player/ps_text/ps_max
@onready var player_ps_min_text = $area_battle/ps_player/ps_text/ps_min
@onready var player_liquid = $area_battle/ps_player/liquid
@onready var battle_options = $buttons/battle_options
@onready var scape_options = $buttons/walk_options
@onready var inventary_options = $buttons/inventary_options
@onready var cursor_buttons_1 := $buttons/selector
@onready var cursor_battle = $buttons/battle_options/buttons/cursor_battle
@onready var time = $Timer
@onready var line = $bar_probavilidad/line
@onready var limit_bar = $bar_probavilidad/limit_bar
@onready var camara = $Camera2D
@onready var enemy_node = $area_battle/area_enemy/enemy

var pos_cursor_1:int
var pos_cursor_battle :int
var seleted_cursor1 :bool = true
var velocidad_linea = 10
var probable = 3
var _linea_moviendose: bool = false
var _linea_parada: bool = false
var resultado_golpe: String = ""
var habilidad_seleccionada: String = ""
var _golpe_aplicado: bool = false
var _turno_enemigo_activo: bool = false
var _tiempo_linea: float = 0.0
var _velocidad_base_linea: float = 10.0
var _factor_velocidad: float = 1.0
var _victoria_mostrada: bool = false
var _derrota_mostrada: bool = false
var _esperando_input_victoria: bool = false
var _esperando_input_derrota : bool = false

var _botones_originales: Dictionary = {}
var _tweens_botones: Dictionary = {}
var _boton_seleccionado: Control = null

var _ultimo_cursor_battle: int = -1
var _ultimo_cursor_1: int = -1
var _inventario: Control = null
var _inventario_abierto: bool = false

const ZONA_FALLO := [13.0, 59.0]
const ZONA_BAJO := [61.0, 210.0]
const ZONA_MEDIO := [208.0, 357.0]
const ZONA_ALTO := [357.0, 382.0]
const ZONA_CRITICO := [380.0, 390.0]

const COLOR_VERDE := Color(0.109804, 1, 0, 1)
const COLOR_AMARILLO := Color(1, 0.85, 0, 1)
const COLOR_ROJO := Color(1, 0.15, 0.15, 1)


func _ready() -> void:
	_registrar_botones_originales()
	reset_battle()

	var flash = ColorRect.new()
	flash.color = Color(1, 1, 1, 0.7)
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash)
	var tw = create_tween()
	tw.tween_property(flash, "color:a", 0.0, 0.45)
	tw.tween_callback(func(): flash.queue_free())

	var nombre = Battles.name_enemy
	if nombre == null or str(nombre) == "":
		nombre = "??? "
	dialogue_txt.text = 'El ' + str(nombre) + ' te a capturado'

	for i in Battles.hability_player.size():
		var grupo = find_child('group_battle_btn'+str(i+1))
		var boton = find_child('battle_btn'+str(i+1))
		if grupo != null:
			grupo.visible = true
		if boton != null:
			boton.text = tr(Battles.hability_player[i])


func _registrar_botones_originales():
	var nombres_principales = ["battle_btn", "inventary_btn", "scape_btn"]
	for n in nombres_principales:
		var b = find_child(n)
		if b != null:
			_botones_originales[b] = {"pos": b.position, "scale": b.scale}
	for i in range(1, 7):
		var b = find_child("battle_btn" + str(i))
		if b != null:
			_botones_originales[b] = {"pos": b.position, "scale": b.scale}


func abrir_cerrar_dialogo(val:bool):
	var dat: float = 1.0 if val else 0.0
	var dialogo_twn = create_tween()
	dialogo_twn.tween_property(dialogo,'modulate:a',dat,0.3)


func abrir_cerrar_bar(op:bool=false):
	barr.visible = op


func linea_prob():
	line.position.x = 14.0
	_linea_moviendose = true
	_linea_parada = false
	_golpe_aplicado = false
	resultado_golpe = ""
	_tiempo_linea = 0.0
	if Battles.dificultad_nivel <= 1:
		_velocidad_base_linea = 180.0
	elif Battles.dificultad_nivel == 2:
		_velocidad_base_linea = 260.0
	else:
		_velocidad_base_linea = 360.0
	_factor_velocidad = randf_range(0.8, 1.2)


func _physics_process(delta: float) -> void:
	if _inventario_abierto == true:
		return
	if _victoria_mostrada == true:
		if _esperando_input_victoria == true and (Input.is_action_just_pressed('ui_z') or Input.is_action_just_pressed('ui_accept')):
			_salir_de_victoria()
		return
	if _derrota_mostrada == true:
		if _esperando_input_derrota == true and Input.is_action_just_pressed('ui_z'):
			_salir_de_derrota()
		return

	if _linea_moviendose == true:
		_tiempo_linea += delta
		var oscilacion = 1.0 + 0.4 * sin(_tiempo_linea * 3.0)
		var velocidad_final = _velocidad_base_linea * _factor_velocidad * oscilacion
		line.position.x += velocidad_final * delta
		if line.position.x >= limit_bar.position.x:
			line.position.x = limit_bar.position.x
			_linea_moviendose = false
			_linea_parada = true
			resultado_golpe = "fallo"
			_aplicar_resultado()

	if _linea_moviendose == true and Input.is_action_just_pressed('ui_z'):
		_linea_moviendose = false
		_linea_parada = true
		_detectar_zona()
		_aplicar_resultado()

	if Input.is_action_just_pressed('ui_z') and cursor_battle.visible == true and _linea_moviendose == false and _linea_parada == false and _turno_enemigo_activo == false:
		habilidad_seleccionada = Battles.hability_player[pos_cursor_battle - 1]
		cerrar_options()
		abrir_cerrar_dialogo(false)
		abrir_cerrar_bar(true)
		linea_prob()

	if seleted_cursor1 == false and _linea_moviendose == false and _turno_enemigo_activo == false:
		cursor_battle.visible = true
		if Input.is_action_just_pressed('ui_down'):
			pos_cursor_battle = _mover_cursor(pos_cursor_battle, 1, Battles.hability_player.size(), 1)
		if Input.is_action_just_pressed('ui_up'):
			pos_cursor_battle = _mover_cursor(pos_cursor_battle, 1, Battles.hability_player.size(), -1)

	if pos_cursor_battle >= 1:
		cursor_battle.position.x = -11.0
		cursor_battle.position.y = 5.0 + (pos_cursor_battle - 1) * 48.0
	if pos_cursor_battle != _ultimo_cursor_battle:
		_ultimo_cursor_battle = pos_cursor_battle
		_animar_boton_seleccionado()
		_mostrar_dano_habilidad()

	if seleted_cursor1 == true and pos_cursor_1 >= 1:
		cursor_buttons_1.position.x = -10.0
		cursor_buttons_1.position.y = 51.0 + (pos_cursor_1 - 1) * 104.0
	if pos_cursor_1 != _ultimo_cursor_1:
		_ultimo_cursor_1 = pos_cursor_1
		_animar_boton_principal()

	if seleted_cursor1 == true and _linea_moviendose == false and _linea_parada == false and _turno_enemigo_activo == false:
		if Input.is_action_just_pressed('ui_down'):
			pos_cursor_1 = _mover_cursor(pos_cursor_1, 1, 3, 1)
		if Input.is_action_just_pressed('ui_up'):
			pos_cursor_1 = _mover_cursor(pos_cursor_1, 1, 3, -1)
		if Input.is_action_just_pressed('ui_z'):
			if pos_cursor_1 == 1:
				mostrar_options("battle")
				seleted_cursor1 = false
				cursor_buttons_1.visible = false
			elif pos_cursor_1 == 2:
				mostrar_options("inventary")
				seleted_cursor1 = false
				cursor_buttons_1.visible = false
				_abrir_inventario()
			elif pos_cursor_1 == 3:
				mostrar_options("scape")
				seleted_cursor1 = false
				cursor_buttons_1.visible = false
				_huir_combate()

	if seleted_cursor1 == false and _linea_moviendose == false and _linea_parada == false and _turno_enemigo_activo == false:
		if Input.is_action_just_pressed('ui_speed'):
			cerrar_options()
			seleted_cursor1 = true
			cursor_buttons_1.visible = true
			cursor_battle.visible = false
			pos_cursor_battle = 1
			_ultimo_cursor_battle = -1
			_ultimo_cursor_1 = -1


func _animar_boton_seleccionado():
	if _boton_seleccionado != null:
		_restaurar_boton(_boton_seleccionado)
	var nuevo = find_child('battle_btn' + str(pos_cursor_battle))
	if nuevo == null:
		_boton_seleccionado = null
		return
	_boton_seleccionado = nuevo
	_animar_boton(nuevo)


func _animar_boton_principal():
	if _boton_seleccionado != null:
		_restaurar_boton(_boton_seleccionado)
	var nombre = ""
	if pos_cursor_1 == 1:
		nombre = "battle_btn"
	elif pos_cursor_1 == 2:
		nombre = "inventary_btn"
	elif pos_cursor_1 == 3:
		nombre = "scape_btn"
	var nuevo = find_child(nombre)
	if nuevo == null:
		_boton_seleccionado = null
		return
	_boton_seleccionado = nuevo
	_animar_boton(nuevo)


func _animar_boton(boton:Control):
	if _tweens_botones.has(boton):
		var t = _tweens_botones[boton]
		if t != null and t.is_valid():
			t.kill()
	var orig = _botones_originales.get(boton, null)
	if orig == null:
		return
	var twn = create_tween()
	twn.set_parallel(true)
	twn.tween_property(boton, "position", orig["pos"] + Vector2(-8, 0), 0.15)
	twn.tween_property(boton, "scale", orig["scale"] * 1.08, 0.15)
	_tweens_botones[boton] = twn


func _restaurar_boton(boton:Control):
	if boton == null:
		return
	if _tweens_botones.has(boton):
		var t = _tweens_botones[boton]
		if t != null and t.is_valid():
			t.kill()
	var orig = _botones_originales.get(boton, null)
	if orig == null:
		return
	var twn = create_tween()
	twn.set_parallel(true)
	twn.tween_property(boton, "position", orig["pos"], 0.15)
	twn.tween_property(boton, "scale", orig["scale"], 0.15)
	_tweens_botones[boton] = twn


func _mostrar_dano_habilidad():
	if cursor_battle.visible == false:
		return
	var idx = pos_cursor_battle - 1
	if idx < 0 or idx >= Battles.hability_player.size():
		return
	var habilidad = Battles.hability_player[idx]
	dialogue_txt.text = Battles.texto_dano_habilidad(habilidad)


func _mover_cursor(pos:int, min:int, max:int, paso:int) -> int:
	var nueva = pos + paso
	if nueva > max:
		nueva = min
	elif nueva < min:
		nueva = max
	return nueva


func _detectar_zona():
	var x = line.position.x
	if x >= ZONA_CRITICO[0] and x <= ZONA_CRITICO[1]:
		resultado_golpe = "critico"
	elif x >= ZONA_ALTO[0] and x <= ZONA_ALTO[1]:
		resultado_golpe = "alto"
	elif x >= ZONA_MEDIO[0] and x <= ZONA_MEDIO[1]:
		resultado_golpe = "medio"
	elif x >= ZONA_BAJO[0] and x <= ZONA_BAJO[1]:
		resultado_golpe = "bajo"
	else:
		resultado_golpe = "fallo"


func _aplicar_resultado():
	if _golpe_aplicado:
		return
	_golpe_aplicado = true
	Battles.extraer_datos_habilidad(habilidad_seleccionada)
	var dano = 0
	if resultado_golpe == "bajo":
		dano = Battles.player_danno_b
	elif resultado_golpe == "medio":
		dano = Battles.player_danno_m
	elif resultado_golpe == "alto":
		dano = Battles.player_danno_a
	elif resultado_golpe == "critico":
		dano = Battles.player_danno_c
	else:
		dano = 0
	if dano > 0:
		dano = Battles.aplicar_defensa(dano, Battles.defensa)
	Battles.ps_enemy = max(0, Battles.ps_enemy - dano)
	_actualizar_barra_enemigo()
	if dano > 0:
		_emitir_particulas_gore()
	var color = "[color=yellow]"
	if resultado_golpe == "critico":
		color = "[color=orange]"
	elif resultado_golpe == "alto":
		color = "[color=green]"
	elif resultado_golpe == "medio":
		color = "[color=white]"
	elif resultado_golpe == "bajo":
		color = "[color=gray]"
	elif resultado_golpe == "fallo":
		color = "[color=red]"
	dialogue_txt.text = "%sGolpe %s[/color]: [b]%d[/b] de daño" % [color, resultado_golpe, dano]
	if Battles.ps_enemy <= 0:
		_victoria()
		return
	_turno_enemigo()


func _emitir_particulas_gore():
	if enemy_node == null:
		return
	var p = CPUParticles2D.new()
	p.color = Color(0.8, 0.05, 0.05, 1)
	p.amount = 24
	p.lifetime = 0.6
	p.initial_velocity_min = 80.0
	p.initial_velocity_max = 220.0
	p.spread = 180.0
	p.direction = Vector2.RIGHT
	p.gravity = Vector2(0, 400)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	p.one_shot = true
	p.emitting = true
	p.global_position = enemy_node.global_position
	add_child(p)
	await get_tree().create_timer(1.0).timeout
	p.queue_free()


func _emitir_particulas_cura():
	if enemy_node == null:
		return
	var p = CPUParticles2D.new()
	p.color = Color(0.2, 1.0, 0.3, 1)
	p.amount = 20
	p.lifetime = 0.9
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 120.0
	p.spread = 40.0
	p.direction = Vector2.UP
	p.gravity = Vector2(0, -80)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	p.one_shot = true
	p.emitting = true
	p.global_position = enemy_node.global_position
	add_child(p)
	await get_tree().create_timer(1.3).timeout
	p.queue_free()


func _animar_ataque_enemigo():
	if enemy_node != null:
		var pos_orig = enemy_node.position
		var twn_lunge = create_tween()
		twn_lunge.tween_property(enemy_node, "position", pos_orig + Vector2(-60, 0), 0.15)
		twn_lunge.tween_property(enemy_node, "position", pos_orig, 0.2)
	if camara != null:
		var pos_cam = camara.position
		var twn_shake = create_tween()
		twn_shake.tween_property(camara, "position", pos_cam + Vector2(8, 0), 0.04)
		twn_shake.tween_property(camara, "position", pos_cam + Vector2(-8, 0), 0.04)
		twn_shake.tween_property(camara, "position", pos_cam + Vector2(6, 0), 0.04)
		twn_shake.tween_property(camara, "position", pos_cam + Vector2(-6, 0), 0.04)
		twn_shake.tween_property(camara, "position", pos_cam, 0.04)
	var flash = ColorRect.new()
	flash.color = Color(1, 0, 0, 0.35)
	flash.size = Vector2(2000, 2000)
	flash.position = Vector2(-500, -500)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash)
	var twn_flash = create_tween()
	twn_flash.tween_property(flash, "color:a", 0.0, 0.3)
	await get_tree().create_timer(0.35).timeout
	flash.queue_free()


func _turno_enemigo():
	_turno_enemigo_activo = true
	await get_tree().create_timer(0.6).timeout
	var r = randf()
	if r < Battles.prob_cura_enemy and Battles.ps_enemy < Battles.ps_enemy_max:
		_curar_enemigo()
	else:
		_ataque_enemigo()
	if Battles.player_ps <= 0:
		_derrota()
		return
	await get_tree().create_timer(0.6).timeout
	_turno_enemigo_activo = false
	_linea_parada = false
	_golpe_aplicado = false
	abrir_cerrar_bar(false)
	abrir_cerrar_dialogo(true)
	seleted_cursor1 = true
	cursor_buttons_1.visible = true
	cursor_battle.visible = false
	pos_cursor_1 = 1
	pos_cursor_battle = 1
	_ultimo_cursor_battle = -1
	_ultimo_cursor_1 = -1


func _curar_enemigo():
	var cura = randi_range(3, 8)
	Battles.ps_enemy = min(Battles.ps_enemy_max, Battles.ps_enemy + cura)
	_actualizar_barra_enemigo()
	_emitir_particulas_cura()
	dialogue_txt.text = "[color=green]El enemigo se cura [b]%d[/b] PS[/color]" % cura


func _ataque_enemigo():
	var ataques = [
		{"dano": Battles.attak_b, "prob": 0.45, "nombre": "bajo"},
		{"dano": Battles.attak_m, "prob": 0.30, "nombre": "medio"},
		{"dano": Battles.attak_a, "prob": 0.18, "nombre": "alto"},
		{"dano": Battles.attak_c, "prob": 0.07, "nombre": "critico"},
	]
	var r = randf()
	var acumulado = 0.0
	var elegido = ataques[0]
	for ataque in ataques:
		acumulado += ataque["prob"]
		if r <= acumulado:
			elegido = ataque
			break
	_animar_ataque_enemigo()
	if randf() < Battles.prob_esquiva_player:
		dialogue_txt.text = "[color=cyan]¡Esquivaste el ataque![/color]"
		return
	var dano = Battles.aplicar_defensa(elegido["dano"], Battles.player_def)
	Battles.player_ps = max(0, Battles.player_ps - dano)
	_actualizar_barra_jugador()
	var color = "[color=red]"
	if elegido["nombre"] == "critico":
		color = "[color=orange]"
	elif elegido["nombre"] == "alto":
		color = "[color=yellow]"
	elif elegido["nombre"] == "medio":
		color = "[color=white]"
	elif elegido["nombre"] == "bajo":
		color = "[color=gray]"
	dialogue_txt.text = "%sEl enemigo ataca (%s)[/color]: [b]%d[/b] de daño" % [color, elegido["nombre"], dano]


func _actualizar_barra_enemigo():
	enemy_ps_min_text.text = str(Battles.ps_enemy)
	enemy_ps_max_text.text = str(Battles.ps_enemy_max)
	var pct = 0.0
	if Battles.ps_enemy_max > 0:
		pct = float(Battles.ps_enemy) / float(Battles.ps_enemy_max)
	var ancho_max = 208.0
	var ancho_destino = ancho_max * pct
	var color_destino = _color_por_porcentaje(pct)
	var twn = create_tween()
	twn.set_parallel(true)
	twn.tween_property(enemy_liquid, "size:x", ancho_destino, 0.4)
	twn.tween_property(enemy_liquid, "color", color_destino, 0.4)


func _actualizar_barra_jugador():
	player_ps_min_text.text = str(Battles.player_ps)
	player_ps_max_text.text = str(Battles.player_ps_max)
	var pct = 0.0
	if Battles.player_ps_max > 0:
		pct = float(Battles.player_ps) / float(Battles.player_ps_max)
	var ancho_max = 208.0
	var ancho_destino = ancho_max * pct
	var color_destino = _color_por_porcentaje(pct)
	var twn = create_tween()
	twn.set_parallel(true)
	twn.tween_property(player_liquid, "size:x", ancho_destino, 0.4)
	twn.tween_property(player_liquid, "color", color_destino, 0.4)


func _color_por_porcentaje(pct:float) -> Color:
	if pct > 0.6:
		return COLOR_VERDE
	elif pct > 0.3:
		return COLOR_AMARILLO
	else:
		return COLOR_ROJO


func _victoria():
	if _victoria_mostrada:
		return
	_victoria_mostrada = true
	var nombre_derrotado = str(Battles.name_enemy)
	if nombre_derrotado != "" and nombre_derrotado != "<null>" and not nombre_derrotado in Autoload.enemigos_derrotados:
		Autoload.enemigos_derrotados.append(nombre_derrotado)
	abrir_cerrar_bar(false)
	cerrar_options()
	seleted_cursor1 = false
	cursor_buttons_1.visible = false
	cursor_battle.visible = false
	var subio = Battles.ganar_recompensas()
	var nombre_enemigo = str(Battles.name_enemy)
	if nombre_enemigo == "" or nombre_enemigo == "<null>":
		nombre_enemigo = "???"
	var texto = "[center][color=gold][b]¡VICTORIA![/b][/color]\n\n"
	texto += "Has derrotado a [color=orange][b]%s[/b][/color]\n\n" % nombre_enemigo
	texto += "[color=yellow]Dinero ganado:[/color] [b]%d[/b]\n" % Battles.recompensa_dinero
	texto += "[color=cyan]Experiencia ganada:[/color] [b]%d[/b]\n\n" % Battles.recompensa_exp
	texto += "[color=white]Nivel:[/color] [b]%d[/b]\n" % Battles.nivel
	texto += "[color=white]Experiencia:[/color] [b]%d / %d[/b]\n" % [Battles.experiencia, Battles.exp_siguiente_nivel]
	if subio == true:
		texto += "\n[color=gold][b]¡SUBISTE DE NIVEL![/b][/color]\n"
	texto += "\n[color=gray]Pulsa [color=green][b]Z[/b][/color] o [color=green][b]Enter[/b][/color] para continuar[/color][/center]"
	dialogue_txt.text = texto
	abrir_cerrar_dialogo(true)
	await get_tree().create_timer(0.4).timeout
	_esperando_input_victoria = true


func _salir_de_victoria():
	_esperando_input_victoria = false
	_reset_autoload_estado()
	var escena = Autoload.esena_actual
	var code = str(Autoload._code_enemy)
	if code == "" or code == "<null>":
		code = "desconocido"
	Autoload._victoria_batalla = code + '-win'
	if escena == "":
		escena = "res://assets/senes/villes/ville5/ville_5_exterior.tscn"
	CambioEsena.transition_to_scene(escena)


func _derrota():
	if _derrota_mostrada:
		return
	_derrota_mostrada = true
	abrir_cerrar_bar(false)
	cerrar_options()
	seleted_cursor1 = false
	cursor_buttons_1.visible = false
	cursor_battle.visible = false
	dialogue_txt.text = "[center][color=red][b]¡DERROTA![/b][/color]\n\nHas sido derrotado.\n\n[color=gray]Pulsa [color=green][b]Z[/b][/color] para continuar[/color][/center]"
	abrir_cerrar_dialogo(true)
	await get_tree().create_timer(0.4).timeout
	_esperando_input_derrota = true


func _salir_de_derrota():
	_esperando_input_derrota = false
	_reset_autoload_estado()
	CambioEsena.transition_to_scene("res://assets/senes/UI/main_menu.tscn")


func _huir_combate():
	Autoload.battle_in = false
	Autoload.huiste_de_batalla = true
	Autoload.enemigo_que_te_persigue = Battles.name_enemy
	Autoload.player_moved = true
	Autoload.dialogue = false
	Autoload.text_charlar = false
	Autoload.dialogue_key_actual = ""
	Autoload.dialogue_options = []
	Autoload.text_dialogue = ""
	CambioEsena.transition_to_scene(Autoload.esena_actual)


func _reset_autoload_estado():
	Autoload.battle_in = false
	Autoload.player_moved = true
	Autoload.dialogue = false
	Autoload.text_charlar = false
	Autoload.dialogue_key_actual = ""
	Autoload.dialogue_options = []
	Autoload.text_dialogue = ""
	Autoload.huiste_de_batalla = false
	Autoload.enemigo_que_te_persigue = ""


func mostrar_options(cual:String):
	var a_battle = 1.0 if cual == "battle" else 0.0
	var a_scape = 1.0 if cual == "scape" else 0.0
	var a_inventary = 1.0 if cual == "inventary" else 0.0
	var t1 = create_tween()
	var t2 = create_tween()
	var t3 = create_tween()
	t1.tween_property(battle_options,'modulate:a',a_battle,0.3)
	t2.tween_property(scape_options,'modulate:a',a_scape,0.3)
	t3.tween_property(inventary_options,'modulate:a',a_inventary,0.3)


func cerrar_options():
	mostrar_options("ninguna")


func reset_battle():
	barr.visible = false
	_victoria_mostrada = false
	_derrota_mostrada = false
	_esperando_input_victoria = false
	_esperando_input_derrota = false
	Battles.extraer_datos_enemy()
	name_enemy.text = str(Battles.name_enemy)
	_actualizar_barra_enemigo()
	_actualizar_barra_jugador()
	pos_cursor_1 = 1
	pos_cursor_battle = 1
	_ultimo_cursor_battle = -1
	_ultimo_cursor_1 = -1
	_linea_moviendose = false
	_linea_parada = false
	_golpe_aplicado = false
	_turno_enemigo_activo = false
	resultado_golpe = ""
	habilidad_seleccionada = ""
	cerrar_options()
	abrir_cerrar_dialogo(true)


func _on_fallo_zone_body_entered(body: Node2D) -> void:
	pass
func _on_fallo_zone_body_exited(body: Node2D) -> void:
	pass
func _on_bajo_zone_body_entered(body: Node2D) -> void:
	pass
func _on_bajo_zone_body_exited(body: Node2D) -> void:
	pass
func _on_medio_zone_body_entered(body: Node2D) -> void:
	pass
func _on_medio_zone_body_exited(body: Node2D) -> void:
	pass
func _on_alto_zone_body_entered(body: Node2D) -> void:
	pass
func _on_alto_zone_body_exited(body: Node2D) -> void:
	pass
func _on_critico_zone_body_entered(body: Node2D) -> void:
	pass
func _on_critico_zone_body_exited(body: Node2D) -> void:
	pass


func _on_battle_btn_pressed() -> void:
	mostrar_options("battle")

func _on_inventary_btn_pressed() -> void:
	mostrar_options("inventary")

func _on_scape_btn_pressed() -> void:
	mostrar_options("scape")

func _on_walk_btn_pressed() -> void:
	mostrar_options("scape")


# -----------------------------------------------------------------------------
# Inventario en batalla
# -----------------------------------------------------------------------------
func _abrir_inventario() -> void:
	if _inventario_abierto == true:
		return
	if _turno_enemigo_activo == true:
		return
	var ruta = "res://assets/senes/UI/ui_inventary.tscn"
	if not ResourceLoader.exists(ruta):
		push_error("[battle] No existe: " + ruta)
		return
	var esc = load(ruta)
	if esc == null:
		return
	_inventario = esc.instantiate()
	add_child(_inventario)
	_inventario.abrir()
	_inventario_abierto = true
	if _inventario.has_signal("objeto_usado"):
		_inventario.objeto_usado.connect(_on_inventario_uso)
	if _inventario.has_signal("objeto_equipado"):
		_inventario.objeto_equipado.connect(_on_inventario_equipado)
	if _inventario.has_signal("objeto_tirado"):
		_inventario.objeto_tirado.connect(_on_inventario_tirado)
	if _inventario.has_signal("cerrado"):
		_inventario.cerrado.connect(_on_inventario_cerrado)


func _cerrar_inventario() -> void:
	if _inventario != null:
		_inventario.queue_free()
		_inventario = null
	_inventario_abierto = false


func _on_inventario_uso(_key, _effect) -> void:
	_actualizar_barra_jugador()
	_cerrar_inventario()
	cerrar_options()
	_turno_enemigo()


func _on_inventario_equipado(_key, _effect) -> void:
	_cerrar_inventario()
	cerrar_options()
	_turno_enemigo()


func _on_inventario_tirado(_key) -> void:
	# Tirar no consume turno.
	pass


func _on_inventario_cerrado() -> void:
	_cerrar_inventario()
	cerrar_options()
	seleted_cursor1 = true
	cursor_buttons_1.visible = true
