@tool extends Node3D

class_name Node_replacer

@export_tool_button("replace") var bt = start

@export var nodes_name : String = "CSGBox3D"

func start():
	
	for child in find_children(nodes_name + "*", "", true):
		var node := Node3D.new()
		add_child(node)
		node.owner = get_tree().edited_scene_root
		node.global_position = child.global_position
