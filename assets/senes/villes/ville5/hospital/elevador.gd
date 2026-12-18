extends Area2D

@onready var animed = $"../../AnimationPlayer"
@onready var time= $"../../Timer"


var accensor = false
func _on_body_entered(body: Node2D) -> void:
	
	animed.play('close_doors')
	
	Autoload.dialogue=true
	
	accensor= true
	
		
func _physics_process(delta: float) -> void:
	
	if Input.is_action_pressed('ui_z') and accensor==true:
		get_tree().change_scene_to_file(Autoload.destino_elevador)
		
	
	pass # Replace with function body.


func _on_body_exited(body: Node2D) -> void:
	animed.play('open_doors')
	
	Autoload.dialogue=false
	#Autoload.text_dialogue=tr('PULSE_Z_ELEVATOR')
	accensor= false
