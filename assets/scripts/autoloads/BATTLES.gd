extends Node


############## datos ####################

var name_enemy ='Dr.Williams'
var res_image ='res://assets/sprites/battles/enemies/'+str(name_enemy)
var ps_enemy
var attak_b
var attak_m
var attak_a
var attak_c
var defensa




# Habilidades
var habilidad_1
var habilidad_2
var habilidad_3
var habilidad_4
var habilidad_5
var habilidad_6
###############
var player_danno_b
var player_danno_m
var player_danno_a
var player_danno_c
var player_def
var player_ps
var player_agi


var hability_player=['PVP']





var habilitys={
	'PVP':['l-1','b-1','m-3','a-5','c-7']
}






# enemigos

var enemies ={
	'Dr.Williams':['ps-25','b-4','m-6','a-8','c-10','def-15']
}







#####################################################
##-----------Funciones--------###########

func extraer_datos_enemy():
	
	for i in enemies[name_enemy]:
		
		
		if str(i).split('-')[0] =='ps':
			ps_enemy= str(i).split('-')[1]
		
		
		elif str(i).split('-')[0] =='b':
			attak_b =	str(i).split('-')[1]
		
		
		elif str(i).split('-')[0] =='m':
			attak_m =	str(i).split('-')[1]
		
		
		elif str(i).split('-')[0] =='a':
			attak_a =	str(i).split('-')[1]
		
		
		elif str(i).split('-')[0] =='c':
			attak_c =	str(i).split('-')[1]
		
		
		elif str(i).split('-')[0] =='def':
			defensa =	str(i).split('-')[1]
		
		
	

func extraer_datos_habilidad(habilidad_usada):
	

	
	for i in habilitys.find_key(habilidad_usada):
	
		if str(i).split('-')[0] =='b':
			player_danno_b =	str(i).split('-')[1]
		
		
		elif str(i).split('-')[0] =='m':
			player_danno_m =	str(i).split('-')[1]
		
		
		elif str(i).split('-')[0] =='a':
			player_danno_a =	str(i).split('-')[1]
		
		
		elif str(i).split('-')[0] =='c':
			player_danno_c =	str(i).split('-')[1]
		
		
		elif str(i).split('-')[0] =='def':
			player_def =	str(i).split('-')[1]
		elif str(i).split('-')[0] =='ps':
			player_ps =	str(i).split('-')[1]
		elif str(i).split('-')[0] =='agi':
			player_agi =	str(i).split('-')[1]
		
	
	

	
	
	
