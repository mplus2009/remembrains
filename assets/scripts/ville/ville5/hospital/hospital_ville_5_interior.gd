extends Node2D
# =============================================================================

@onready var animed = $AnimationPlayer
@onready var player = $player/player
@onready var jugador = $player
@onready var spawn_actual = $spawns/spawn_actual

var _fade_en_curso: bool = false


func _ready() -> void:
	if Autoload.spawn_x_actual != null and Autoload.spawn_y_actual != null:
		# Volviendo de batalla: usar la posición guardada.
		jugador.global_position = Vector2(Autoload.spawn_x_actual, Autoload.spawn_y_actual)
		_forzar_habitacion_visible()
	else:
		# Primera vez: usar el spawn por defecto.
		var posicion = find_child(Autoload.spawn)
		if posicion != null:
			jugador.position = Vector2(posicion.position.x, posicion.position.y)


func _forzar_habitacion_visible() -> void:
	var nodo_pos = find_child(Autoload.pos_h)
	if nodo_pos != null:
		nodo_pos.modulate.a = 1.0
	var nodo_pre = find_child(Autoload.pre_h)
	if nodo_pre != null and nodo_pre != nodo_pos:
		nodo_pre.modulate.a = 0.0


func animed_habitacion() -> void:
	if _fade_en_curso:
		return
	_fade_en_curso = true
	Autoload.animed_h = false
	var nodo_pos = find_child(Autoload.pos_h)
	var nodo_pre = find_child(Autoload.pre_h)
	var tw_pos = create_tween()
	var tw_pre = create_tween()
	if nodo_pos != null:
		tw_pos.tween_property(nodo_pos, 'modulate:a', 1.0, 0.6)
	if nodo_pre != null and nodo_pre != nodo_pos:
		tw_pre.tween_property(nodo_pre, 'modulate:a', 0.0, 0.6)
	await get_tree().create_timer(0.9).timeout
	_fade_en_curso = false


func reiniciar_por_dosis_doctor():
	if Autoload.reinicio_dosis ==true:
		Autoload.vars['inicio']=false
		CambioEsena.transition_to_scene(Autoload.esenas_url['hospital_interior'])
		


func _physics_process(_delta: float) -> void:
	if Autoload.animed_h == true:
		animed_habitacion()
		reiniciar_por_dosis_doctor()
	
