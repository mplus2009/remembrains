extends Area2D

@export var pre_h = ''
@export var pos_h = ''


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	Autoload.pre_h = pre_h
	Autoload.pos_h = pos_h
	Autoload.animed_h = true
