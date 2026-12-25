extends Area2D

@onready var animed = $"../../AnimationPlayer"
@onready var time= $"../../Timer"


var accensor = false
func _on_body_entered(body: Node2D) -> void:
	
	animed.play('close_doors')
	
	Autoload.text_accion=true
	Autoload.txt_text_accion =tr('PULSE_Z_ELEVATOR')
	accensor= true
	Autoload.dialogue =true
	Autoload.zone_dialogue= false
	
		
func _physics_process(delta: float) -> void:
	
	if Input.is_action_pressed('ui_z') and accensor==true:
		Autoload.spawn= 'spwn-elevator-1_2'
		CambioEsena.transition_to_scene(Autoload.esena_next)
	
	pass # Replace with function body.


func _on_body_exited(body: Node2D) -> void:
	animed.play('open_doors')
	
	Autoload.text_accion=false
	#Autoload.text_dialogue=tr('PULSE_Z_ELEVATOR')
	accensor= false
	Autoload.dialogue =false
	Autoload.zone_dialogue= false
