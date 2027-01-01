@tool
extends EditorPlugin
# =============================================================================
# plugin.gd
# Punto de entrada. Registra el editor como "main screen".
# =============================================================================

const RUTA_GRAFO := "res://addons/FiF-Studio_dialogues/dialogue_graph.tscn"

var _grafo: Control = null


func _enter_tree() -> void:
	if not ResourceLoader.exists(RUTA_GRAFO):
		push_error("[FiF] No existe la escena: " + RUTA_GRAFO)
		return
	var escena = load(RUTA_GRAFO)
	if escena == null:
		push_error("[FiF] No se pudo cargar la escena.")
		return
	_grafo = escena.instantiate()
	if _grafo == null:
		push_error("[FiF] No se pudo instanciar la escena.")
		return

	var main_screen = EditorInterface.get_editor_main_screen()
	if main_screen == null:
		push_error("[FiF] No hay main screen.")
		return

	_grafo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_grafo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_screen.add_child(_grafo)
	_grafo.hide()
	print("[FiF] Plugin cargado correctamente.")


func _exit_tree() -> void:
	if _grafo != null:
		_grafo.queue_free()
		_grafo = null


func _has_main_screen() -> bool:
	return true


func _make_visible(visible: bool) -> void:
	if _grafo == null:
		return
	_grafo.visible = visible
	if visible:
		_grafo.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_grafo.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _get_plugin_name() -> String:
	return "Diálogos"


func _get_plugin_icon() -> Texture2D:
	var tema = EditorInterface.get_editor_theme()
	if tema == null:
		return null
	var icono = tema.get_icon("GraphEdit", "EditorIcons")
	if icono == null:
		icono = tema.get_icon("Script", "EditorIcons")
	return icono
