extends CanvasLayer

var _overlay: ColorRect
var _active: bool = false

func _ready() -> void:
	layer = 100
	follow_viewport_enabled = false
	_overlay = ColorRect.new()
	_overlay.color = Color(0, 0, 0, 0)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay)
	_fit_to_screen()

func _fit_to_screen() -> void:
	_overlay.position = Vector2.ZERO
	_overlay.size = get_viewport().get_visible_rect().size

func transition_to_scene(path: String, dur: float = 0.4) -> void:
	if _active:
		return
	_active = true
	_fit_to_screen()

	# Resetear estado de diálogo al cambiar de escena.
	Autoload.dialogue = false
	Autoload.text_charlar = false
	Autoload.text_accion = false
	Autoload.dialogue_key_actual = ""
	Autoload.dialogue_options = []
	Autoload.text_dialogue = ""
	Autoload.player_moved = true

	var tw := create_tween()
	tw.tween_property(_overlay, "color:a", 1.0, dur)
	tw.tween_callback(func(): get_tree().change_scene_to_file(path))
	tw.tween_interval(0.1)
	tw.tween_property(_overlay, "color:a", 0.0, dur)
	tw.tween_callback(func(): _active = false)
