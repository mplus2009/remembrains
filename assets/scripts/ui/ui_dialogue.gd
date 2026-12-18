extends Control

@onready var buttons = $buttons
@onready var animed = $AnimationPlayer
@onready var texts = $zone_dialogue/text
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
		
