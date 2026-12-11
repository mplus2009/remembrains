extends CharacterBody2D

var velocidad = 10        #velocidad del jugador
var dialoge= false		  #valor de si esta ativado el dialogo (vincular a autoload)


func _physics_process(delta: float) -> void:
	
	
	if dialoge == false: # esto es para cuando el jugador este en un dialogo no se mueva
	
		#            movimiento del jugador hacia arriba
		if Input.is_action_pressed("ui_up"):
			position.y -= velocidad
			move_and_slide()
		#            movimiento del jugador hacia la derecha
		if Input.is_action_pressed("ui_right"):
			position.x += velocidad	
			move_and_slide()
		#             movimiento del jugador hacia la izquierda
		if Input.is_action_pressed("ui_left"):
			position.x -= velocidad
			move_and_slide()
		
		#             movimiento del jugador hacia abajo
		if Input.is_action_pressed("ui_down"):
			position.y += velocidad
			move_and_slide()
