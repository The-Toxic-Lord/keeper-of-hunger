extends Area3D

class_name Teleport

@export var teleport_vector : Vector3
@export var enemy : Enemy

func _on_body_entered(body: Node3D) -> void:
	if body is not Player:
		return
	body.global_position += teleport_vector
	ObjectLink.weather_manager.disable()
	enemy.start()
	ObjectLink.map_manager.teleport_skip()
