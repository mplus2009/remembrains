extends CanvasLayer
# =============================================================================
# battle_transition.gd
# Círculo negro que se cierra alrededor del jugador.
# =============================================================================

var _control: Control
var _rect: ColorRect
var _shader: ShaderMaterial
var _activo: bool = false

const SHADER_CODE := """
shader_type canvas_item;
uniform float radius : hint_range(0.0, 1.5) = 1.5;
uniform vec2 center = vec2(0.5, 0.5);
uniform float aspect = 1.777;
void fragment() {
	vec2 uv = UV;
	uv.x *= aspect;
	vec2 c = center;
	c.x *= aspect;
	float d = distance(uv, c);
	float a = smoothstep(radius - 0.02, radius + 0.02, d);
	COLOR = vec4(0.0, 0.0, 0.0, a);
}
"""


func _ready() -> void:
	layer = 90

	# Control contenedor que ocupa toda la pantalla.
	_control = Control.new()
	_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_control)

	_rect = ColorRect.new()
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shader = ShaderMaterial.new()
	var sh = Shader.new()
	sh.code = SHADER_CODE
	_shader.shader = sh
	_rect.material = _shader
	_control.add_child(_rect)

	_shader.set_shader_parameter("radius", 1.5)
	_shader.set_shader_parameter("center", Vector2(0.5, 0.5))
	_shader.set_shader_parameter("aspect", float(get_viewport().size.x) / float(get_viewport().size.y))


func cerrar_en(world_pos: Vector2, dur: float, al_terminar: Callable) -> void:
	if _activo:
		return
	_activo = true

	# Convertir world_pos a UV de pantalla usando la cámara activa.
	var vp_size = get_viewport().size
	var canvas_xform = get_viewport().get_canvas_transform()
	var screen_pos = canvas_xform * world_pos
	var center = Vector2(screen_pos.x / vp_size.x, screen_pos.y / vp_size.y)
	_shader.set_shader_parameter("center", center)
	_shader.set_shader_parameter("aspect", float(vp_size.x) / float(vp_size.y))

	var tw = create_tween()
	tw.tween_method(_set_radius, 1.5, 0.0, dur)
	tw.tween_callback(al_terminar)


func _set_radius(r: float) -> void:
	_shader.set_shader_parameter("radius", r)
