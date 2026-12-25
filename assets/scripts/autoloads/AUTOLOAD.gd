extends Node
#datos 
var capitulo 
var inventary 
var habilidad
var mision_list
var player_moved
##habitacion anterior
var pre_h
##Habitacion posterior
var pos_h

var animed_h =false
var elevador_animed= false


#interfaz
var dialogue
var options_dialogue = false
var misions = false
var destino_elevador = ''
var text_dialogue
var esena_next
var text_accion
var txt_text_accion
var zone_dialogue
var spawn ='spwn-bed'

var joystick_direction: Vector2 = Vector2.ZERO







##Por el momento esto no se va a utilizar#######
"""

var diccionario={
	'capitulo' = 0,
	'inventary' ={},
	'habilidad'= {'PVP':1},
	'mision_list'={},
	'player_moved'=false	
}


func save(dicc :):
	var json_texto = JSON.stringify(dicc)

# Abrir archivo para escribir
	var archivo = FileAccess.open("user://SAVE.json", FileAccess.WRITE)
	archivo.store_string(dicc)
	archivo.close()
	archivo = FileAccess.open("user://SAVE.json", FileAccess.READ)
	print(archivo.get_as_text())
 """
