extends Node2D

@export var esena_next=''


func _physics_process(delta: float) -> void:

	Autoload.esena_next = esena_next
