extends Node
#datos 
var capitulo 
var inventary 
var habilidad
var mision_list
var player_moved
var pre_h
var pos_h
var animed_h =false

#interfaz
var dialogue = false
var options_dialogue = false
var misions = false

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
	
