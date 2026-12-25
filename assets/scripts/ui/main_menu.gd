extends Control

## Escena que se carga al iniciar partida.
const ESCENA_JUEGO := 'res://assets/senes/villes/ville5/hospital/hospital_ville_5_interior.tscn'

@onready var aviso: Label = $Centro/Contenido/Aviso
@onready var boton_iniciar: Button = $Centro/Contenido/Botones/IniciarPartida


func _ready() -> void:
	aviso.hide()
	boton_iniciar.grab_focus()


func _on_iniciar_partida_pressed() -> void:
	var error := get_tree().change_scene_to_file(ESCENA_JUEGO)
	#Autoload.save(Autoload.diccionario)
	if error != OK:
		_mostrar_aviso("No se pudo cargar la partida (error %d)." % error)


func _on_cargar_partida_pressed() -> void:
	_mostrar_aviso("Cargar partida: próximamente.")


func _on_ajustes_pressed() -> void:
	_mostrar_aviso("Ajustes: próximamente.")


func _on_salir_pressed() -> void:
	get_tree().quit()


func _mostrar_aviso(texto: String) -> void:
	aviso.text = texto
	aviso.show()
