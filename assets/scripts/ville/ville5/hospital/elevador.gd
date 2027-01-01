extends Area2D
# =============================================================================
# elevador.gd
# =============================================================================

@onready var animed = $"../../AnimationPlayer"
@onready var time = $"../../Timer"

var accensor = false
var _viajando = false


func _on_body_entered(body: Node2D) -> void:
	animed.play('close_doors')
	Autoload.text_accion = true
	Autoload.txt_text_accion = tr('PULSE_Z_ELEVATOR')
	accensor = true


func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed('ui_z') and accensor == true and not _viajando:
		_iniciar_viaje()


func _iniciar_viaje() -> void:
	_viajando = true
	Autoload.text_accion = false

	var cam = get_viewport().get_camera_2d()
	var pos_orig = Vector2.ZERO
	if cam != null:
		pos_orig = cam.position

	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cl = CanvasLayer.new()
	cl.layer = 95
	cl.add_child(overlay)
	add_child(cl)

	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(overlay, "color:a", 1.0, 0.8)

	if cam != null:
		var tw_cam = create_tween()
		for i in range(8):
			var dy = 6.0 if i % 2 == 0 else -6.0
			tw_cam.tween_property(cam, "position", pos_orig + Vector2(0, dy), 0.05)
		tw_cam.tween_property(cam, "position", pos_orig, 0.05)

	await tw.finished
	Autoload.spawn = 'spwn-elevator-1_2'
	CambioEsena.transition_to_scene(Autoload.esena_next)


func _on_body_exited(body: Node2D) -> void:
	animed.play('open_doors')
	Autoload.text_accion = false
	accensor = false
	_viajando = false
