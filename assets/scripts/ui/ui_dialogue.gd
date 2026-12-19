extends Control

@onready var buttons = $buttons
@onready var animed = $AnimationPlayer
@onready var texts = $zone_dialogue/text
@onready var text_accion = $text_accion/accion_text
@onready var zone_dialogue = $zone_dialogue

#funcion para la seleccion de botones
func botones_accion():
	pass

func  texto_new():
	print(Autoload.text_dialogue)
	#texts.tr(Autoload.text_dialogue)



func _physics_process(delta: float) -> void:
	if Autoload.options_dialogue == false:
		buttons.visible=false
	elif  Autoload.options_dialogue == true:
		buttons.visible = true
	
	if Autoload.dialogue ==true:
		texto_new()
	
	if Autoload.zone_dialogue == false:
		zone_dialogue.visible = false
		
	
	
	if Autoload.text_accion ==true:
		text_accion.visible=true
		text_accion.text = Autoload.txt_text_accion
	
	if Autoload.text_accion ==false:
		text_accion.visible=false
		
