extends CanvasLayer
# =============================================================================
# eye_transition.gd
# Animación de párpados que se cierran (ojos agotados).
# Uso:
#   var et = preload("res://assets/scripts/ui/eye_transition.gd").new()
#   add_child(et)
#   et.cerrar_ojos(1.2, func(): cambiar_escena())
# =============================================================================

var _top: ColorRect
var _bottom: ColorRect
var _mid: ColorRect
var _activo: bool = false


func _ready() -> void:
	layer = 95

	# Fondo negro (se ve cuando los párpados se cierran del todo).
	_mid = ColorRect.new()
	_mid.color = Color(0, 0, 0, 1)
	_mid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_mid)

	# Párpado superior (empieza fuera de pantalla, arriba).
	_top = ColorRect.new()
	_top.color = Color(0.05, 0.05, 0.08, 1)
	_top.anchor_left = 0.0
	_top.anchor_right = 1.0
	_top.anchor_top = 0.0
	_top.anchor_bottom = 0.0
	_top.offset_left = 0
	_top.offset_top = -100
	_top.offset_right = 0
	_top.offset_bottom = 0
	_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_top)

	# Párpado inferior (empieza fuera de pantalla, abajo).
	_bottom = ColorRect.new()
	_bottom.color = Color(0.05, 0.05, 0.08, 1)
	_bottom.anchor_left = 0.0
	_bottom.anchor_right = 1.0
	_bottom.anchor_top = 1.0
	_bottom.anchor_bottom = 1.0
	_bottom.offset_left = 0
	_bottom.offset_top = 0
	_bottom.offset_right = 0
	_bottom.offset_bottom = 0
	_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bottom)


func cerrar_ojos(dur: float, al_terminar: Callable) -> void:
	if _activo:
		return
	_activo = true

	var vp_h = get_viewport().size.y

	# Párpado superior baja hasta la mitad.
	var tw_top = create_tween()
	tw_top.tween_property(_top, "offset_bottom", vp_h / 2.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Párpado inferior sube hasta la mitad.
	var tw_bot = create_tween()
	tw_bot.tween_property(_bottom, "offset_top", -vp_h / 2.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Esperar a que terminen y llamar al callback.
	await tw_top.finished
	await tw_bot.finished
	al_terminar.call()


func abrir_ojos(dur: float, al_terminar: Callable = Callable()) -> void:
	if not _activo:
		return
	var vp_h = get_viewport().size.y
	var tw_top = create_tween()
	tw_top.tween_property(_top, "offset_bottom", 0.0, dur)
	var tw_bot = create_tween()
	tw_bot.tween_property(_bottom, "offset_top", 0.0, dur)
	await tw_top.finished
	await tw_bot.finished
	_activo = false
	if al_terminar.is_valid():
		al_terminar.call()
