extends Node
# =============================================================================
# BATTLES.gd
# Datos de combate.
# =============================================================================

var name_enemy = "Dr.Williams"
var res_image = 'res://assets/sprites/battles/enemies/' + str(name_enemy)
var ps_enemy = 0
var ps_enemy_max = 0
var attak_b = 0
var attak_m = 0
var attak_a = 0
var attak_c = 0
var defensa = 0
var prob_cura_enemy = 0.15
var recompensa_dinero = 0
var recompensa_exp = 0

var player_danno_b = 0
var player_danno_m = 0
var player_danno_a = 0
var player_danno_c = 0
var player_def = 10
var player_ps = 50
var player_ps_max = 50
var player_agi = 5
var prob_esquiva_player = 0.1

var dinero: int = 0
var experiencia: int = 0
var nivel: int = 1
var exp_siguiente_nivel: int = 100

var dificultad_nivel = 2

var hability_player = ['PVP','bisturi','cuchilo viejo','calcetin ','revolver','cuca']

var habilitys = {
	'PVP':      ['l-1','b-31','m-33','a-35','c-37'],
	'bisturi':  ['l-1','b-2','m-4','a-6','c-8'],
	'cuchilo viejo': ['l-1','b-2','m-3','a-5','c-7'],
	'calcetin ': ['l-1','b-1','m-2','a-3','c-5'],
	'revolver': ['l-1','b-3','m-5','a-7','c-10'],
	'cuca':     ['l-1','b-1','m-2','a-4','c-6'],
}

var enemies = {
	'Dr.Williams': ['ps-25','b-54','m-56','a-58','c-60','def-15','din-30','exp-40'],
	'guardia Pedro': ['ps-25','b-54','m-56','a-58','c-60','def-15','din-30','exp-40']
}


func extraer_datos_enemy():
	if name_enemy == null or str(name_enemy) == "":
		push_error("[BATTLES] name_enemy vacío o null")
		return
	if not enemies.has(name_enemy):
		push_error("[BATTLES] Enemigo no existe: " + str(name_enemy))
		return
	for i in enemies[name_enemy]:
		var tipo = str(i).split('-')[0]
		var valor = int(str(i).split('-')[1])
		if tipo == 'ps':
			ps_enemy = valor
			ps_enemy_max = valor
		elif tipo == 'b':
			attak_b = valor
		elif tipo == 'm':
			attak_m = valor
		elif tipo == 'a':
			attak_a = valor
		elif tipo == 'c':
			attak_c = valor
		elif tipo == 'def':
			defensa = valor
		elif tipo == 'din':
			recompensa_dinero = valor
		elif tipo == 'exp':
			recompensa_exp = valor


func extraer_datos_habilidad(habilidad_usada):
	var lista = habilitys.get(habilidad_usada, [])
	for i in lista:
		var tipo = str(i).split('-')[0]
		var valor = int(str(i).split('-')[1])
		if tipo == 'b':
			player_danno_b = valor
		elif tipo == 'm':
			player_danno_m = valor
		elif tipo == 'a':
			player_danno_a = valor
		elif tipo == 'c':
			player_danno_c = valor
		elif tipo == 'def':
			player_def = valor
		elif tipo == 'ps':
			player_ps = valor
		elif tipo == 'agi':
			player_agi = valor


func aplicar_defensa(dano:int, def:int) -> int:
	var resultado = dano - def
	if resultado < 1 and dano > 0:
		resultado = 1
	return resultado


func texto_dano_habilidad(habilidad:String) -> String:
	var lista = habilitys.get(habilidad, [])
	var b = 0
	var m = 0
	var a = 0
	var c = 0
	for i in lista:
		var tipo = str(i).split('-')[0]
		var valor = int(str(i).split('-')[1])
		if tipo == 'b':
			b = valor
		elif tipo == 'm':
			m = valor
		elif tipo == 'a':
			a = valor
		elif tipo == 'c':
			c = valor
	return "[color=gray]Bajo[/color] [b]%d[/b] | [color=white]Medio[/color] [b]%d[/b] | [color=green]Alto[/color] [b]%d[/b] | [color=orange]Crítico[/color] [b]%d[/b]" % [b, m, a, c]


func ganar_recompensas() -> bool:
	dinero += recompensa_dinero
	experiencia += recompensa_exp
	var subio = false
	while experiencia >= exp_siguiente_nivel:
		experiencia -= exp_siguiente_nivel
		nivel += 1
		exp_siguiente_nivel = int(exp_siguiente_nivel * 1.5)
		subio = true
	return subio
