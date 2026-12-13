extends Node3D

class_name Cable_loader

@export var target : Node3D

func start():
	ObjectLink.map_manager.connect_with_cable(global_position, target.global_position)
