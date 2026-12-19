extends Node2D
@onready var animed = $AnimationPlayer
@onready var player = $player/player

func _ready() -> void:
	var posicion = find_child(Autoload.spawn)
	player.position.x=posicion.position.x
	player.position.y=posicion.position.y


func animed_habitacion():
	
	
	
	Autoload.animed_h =false
	var twn_pos =create_tween()
	var twn_pre =create_tween()
	twn_pos.tween_property(find_child(Autoload.pos_h),'modulate:a',1.0,0.5)
	twn_pre.tween_property(find_child(Autoload.pre_h),'modulate:a',0.0,0.5)
	

func _physics_process(delta: float) -> void:
	
	
	
	if Autoload.animed_h==true:
		animed_habitacion()
	else:
		pass
	
