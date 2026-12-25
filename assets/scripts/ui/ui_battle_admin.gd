extends Control
@onready var barr=$bar_probavilidad
@onready var dialogo = $dialogue
@onready var enemy_ps_max_text =$area_battle/ps_enemy/ps_text/ps_max
@onready var enemy_ps_min_text =$area_battle/ps_enemy/ps_text/ps_min
@onready var name_enemy =$area_battle/ps_enemy/name_enemy
@onready var battle_options =$buttons/battle_options
@onready var walk_options =$buttons/walk_options
@onready var inventary_options =$buttons/inventary_options
@onready var cursor_buttons_1 = $buttons/selector


var fallo = 0
var bajo = 2
var medio = 4
var alto = 6
var critico = 8
var pos_cursor_1
var pos_cursor_battle
var pos_cursor_walk
var seleted_cursor1= true

func _ready() -> void:
	reset_battle()
	

	for i in Battles.hability_player.size():
		print(i)
		if Battles.hability_player[i] =='':
			break
		else:
			
			var prob = i+1
			find_child('group_battle_btn1').visible=true
			find_child('battle_btn'+str(i)).text =Battles.hability_player[i]
		
		
	
	
	
func _physics_process(delta: float) -> void:
	
	if pos_cursor_1 ==1 and seleted_cursor1==true:
		cursor_buttons_1.position.x =-10 
		cursor_buttons_1.position.y =51.0
	elif pos_cursor_1 ==2 and seleted_cursor1==true:
		cursor_buttons_1.position.x =-10 
		cursor_buttons_1.position.y =155.0
	elif pos_cursor_1 ==3 and seleted_cursor1==true:
		cursor_buttons_1.position.x =-10 
		cursor_buttons_1.position.y =259

	if seleted_cursor1 ==true:
		if Input.is_action_just_pressed('ui_down'):
			if pos_cursor_1 < 3:
				pos_cursor_1 +=1
			elif  pos_cursor_1==3:
				pos_cursor_1 =1
		if Input.is_action_just_pressed('ui_up'):
			if pos_cursor_1 > 1:
				pos_cursor_1 -=1
			elif  pos_cursor_1==1:
				pos_cursor_1 =3
		
		if Input.is_action_just_pressed('ui_z'):
			
			if pos_cursor_1==1:
				battle_presionado()
				seleted_cursor1=false
			elif pos_cursor_1==2:
				walk_presionado()
				seleted_cursor1=false
			elif pos_cursor_1==3:
				inventary_presionado()
				seleted_cursor1=false
	if seleted_cursor1 == false :
		if Input.is_action_just_pressed('ui_speed'):
			cerrar_options()
			seleted_cursor1= true

func probabilidad():
	pass


func dialogue():
	dialogo.visible= true



######################################
##iniciar batalla desde cero
func reset_battle():
	
	barr.visible=false
	Battles.extraer_datos_enemy()
	enemy_ps_max_text.text = Battles.ps_enemy
	enemy_ps_min_text.text = Battles.ps_enemy
	name_enemy.text=Battles.name_enemy
	battle_options.visible=false
	pos_cursor_1 =1
	pos_cursor_battle =1
	














########################################
##   Si el jugador falla

func _on_fallo_zone_body_entered(body: Node2D) -> void:
	pass # Replace with function body.

## sale del fallo

func _on_fallo_zone_body_exited(body: Node2D) -> void:
	pass # Replace with function body.


###################################
# si es bajo


func _on_bajo_zone_body_entered(body: Node2D) -> void:
	pass # Replace with function body.

## sale del bajo

func _on_bajo_zone_body_exited(body: Node2D) -> void:
	pass # Replace with function body.



#######################################
##  si es medio

func _on_medio_zone_body_entered(body: Node2D) -> void:
	pass # Replace with function body.

## Sale del medio

func _on_medio_zone_body_exited(body: Node2D) -> void:
	pass # Replace with function body.



#######################################
## si es alto

func _on_alto_zone_body_entered(body: Node2D) -> void:
	pass # Replace with function body.

## sale del alto

func _on_alto_zone_body_exited(body: Node2D) -> void:
	pass # Replace with function body.



##########################################
## si es critico

func _on_critico_zone_body_exited(body: Node2D) -> void:
	pass # Replace with function body.

## sale del critico

func _on_critico_zone_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	pass # Replace with function body.




func cerrar_options():
	battle_options.visible=false
	walk_options.visible=false
	inventary_options.visible=false

func battle_presionado():
	battle_options.visible=true
	walk_options.visible=false
	inventary_options.visible=false

func walk_presionado():
	battle_options.visible=false
	walk_options.visible=true
	inventary_options.visible=false

func inventary_presionado():
	battle_options.visible=false
	walk_options.visible=false
	inventary_options.visible=true




#################################
## si el boton battle es precionado

func _on_battle_btn_pressed() -> void:
	battle_presionado()
	
func _on_walk_btn_pressed() -> void:
	walk_presionado()


func _on_inventary_btn_pressed() -> void:
	inventary_presionado()
